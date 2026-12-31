import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../data/timetable_repository.dart';
import '../widgets/subject_color_palette.dart';
import '../widgets/timetable_day_strip.dart';
import '../widgets/timetable_day_timeline.dart';
import '../widgets/timetable_period_sheet.dart';
import '../widgets/timetable_summary_strip.dart';
import '../widgets/timetable_week_grid.dart';

enum _TimetableDisplayMode { weekGrid, dayTimeline }

/// Unified visual timetable screen for both Teachers (`MyTimetableScreen()`)
/// and Students/Parents (`MyTimetableScreen.classTimetable(...)`).
class MyTimetableScreen extends ConsumerStatefulWidget {
  const MyTimetableScreen({super.key})
      : classId = null,
        sectionId = null,
        headerLabel = null;

  /// Student / Parent read-only class timetable view.
  const MyTimetableScreen.classTimetable({
    super.key,
    required int this.classId,
    required int this.sectionId,
    this.headerLabel,
  });

  final int? classId;
  final int? sectionId;
  final String? headerLabel;

  bool get isClassMode => classId != null && sectionId != null;

  @override
  ConsumerState<MyTimetableScreen> createState() => _MyTimetableScreenState();
}

class _MyTimetableScreenState extends ConsumerState<MyTimetableScreen> {
  _TimetableDisplayMode _displayMode = _TimetableDisplayMode.weekGrid;
  late int _selectedDay = DateTime.now().weekday.clamp(1, 6);
  int? _highlightSubjectId;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (widget.isClassMode) {
      final key = (classId: widget.classId!, sectionId: widget.sectionId!);
      ref.invalidate(classTimetableBundleProvider(key));
      await ref.read(classTimetableBundleProvider(key).future);
    } else {
      ref.invalidate(weeklyTimetableBundleProvider);
      await ref.read(weeklyTimetableBundleProvider.future);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncBundle = widget.isClassMode
        ? ref.watch(
            classTimetableBundleProvider(
              (classId: widget.classId!, sectionId: widget.sectionId!),
            ),
          )
        : ref.watch(weeklyTimetableBundleProvider);

    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return RefreshIndicator(
      color: accent,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm + 2,
          AppSpacing.md,
          AppSpacing.bottomBarClearance,
        ),
        children: [
          if (widget.headerLabel != null && widget.headerLabel!.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.groups_rounded, size: 15, color: accent),
                const SizedBox(width: 6),
                Text(
                  widget.headerLabel!,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          _ViewModeSwitcher(
            selected: _displayMode,
            onChanged: (mode) => setState(() => _displayMode = mode),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          asyncBundle.when(
            loading: () => const ShamaLoadingList(itemCount: 5, itemHeight: 72),
            error: (err, _) => ShamaErrorState(
              title: 'Could not load timetable',
              message: err.toString(),
              onRetry: _refresh,
            ),
            data: (bundle) {
              if (bundle.isEmpty) {
                return ShamaEmptyState(
                  icon: Icons.schedule_rounded,
                  title: 'No timetable configured',
                  message: widget.isClassMode
                      ? 'No periods or classes have been scheduled for this class yet.'
                      : 'You have no assigned periods in this academic year yet.',
                );
              }

              final colorIndexMap = SubjectColorPalette.buildIndexMap(
                bundle.entries.map(
                  (e) => (id: e.subjectId, name: e.subjectName),
                ),
              );
              final subjects = bundle.distinctSubjects;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TimetableSummaryStrip(
                    bundle: bundle,
                    selectedDay: _selectedDay,
                    isWeekView: _displayMode == _TimetableDisplayMode.weekGrid,
                    now: _now,
                  ),
                  if (subjects.length > 1) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _SubjectHighlightBar(
                      subjects: subjects,
                      selectedSubjectId: _highlightSubjectId,
                      colorIndexMap: colorIndexMap,
                      onSelect: (id) =>
                          setState(() => _highlightSubjectId = id),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm + 2),
                  if (_displayMode == _TimetableDisplayMode.weekGrid)
                    TimetableWeekGrid(
                      bundle: bundle,
                      colorIndexMap: colorIndexMap,
                      now: _now,
                      highlightSubjectId: _highlightSubjectId,
                      onTapEntry: (entry, period) => showTimetablePeriodSheet(
                        context,
                        entry: entry,
                        period: period,
                        mode: bundle.mode,
                        colorIndexMap: colorIndexMap,
                      ),
                    )
                  else ...[
                    TimetableDayStrip(
                      selectedDay: _selectedDay,
                      todayDayOfWeek: _now.weekday,
                      countForDay: bundle.entryCountForDay,
                      onSelectDay: (day) =>
                          setState(() => _selectedDay = day),
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                    TimetableDayTimeline(
                      bundle: bundle,
                      dayOfWeek: _selectedDay,
                      colorIndexMap: colorIndexMap,
                      now: _now,
                      highlightSubjectId: _highlightSubjectId,
                      onTapEntry: (entry, period) => showTimetablePeriodSheet(
                        context,
                        entry: entry,
                        period: period,
                        mode: bundle.mode,
                        colorIndexMap: colorIndexMap,
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ViewModeSwitcher extends StatelessWidget {
  const _ViewModeSwitcher({
    required this.selected,
    required this.onChanged,
  });

  final _TimetableDisplayMode selected;
  final ValueChanged<_TimetableDisplayMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkInput : const Color(0xFFEEF2F6),
        borderRadius: BorderRadius.circular(AppRadius.control + 2),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              icon: Icons.grid_view_rounded,
              label: 'Week Grid',
              isSelected: selected == _TimetableDisplayMode.weekGrid,
              accent: accent,
              onTap: () => onChanged(_TimetableDisplayMode.weekGrid),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              icon: Icons.view_agenda_rounded,
              label: 'Day View',
              isSelected: selected == _TimetableDisplayMode.dayTimeline,
              accent: accent,
              onTap: () => onChanged(_TimetableDisplayMode.dayTimeline),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: isSelected ? scheme.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.control),
      elevation: isSelected ? 0.5 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? accent : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? accent : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubjectHighlightBar extends StatelessWidget {
  const _SubjectHighlightBar({
    required this.subjects,
    required this.selectedSubjectId,
    required this.colorIndexMap,
    required this.onSelect,
  });

  final List<({int? subjectId, String label})> subjects;
  final int? selectedSubjectId;
  final Map<String, int> colorIndexMap;
  final ValueChanged<int?> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return SizedBox(
      height: 30,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _FilterPill(
            label: 'All',
            isSelected: selectedSubjectId == null,
            activeBg: accent,
            activeFg: AppColors.onColorFor(accent),
            activeBorder: accent,
            onTap: () => onSelect(null),
          ),
          for (final sub in subjects)
            if (sub.subjectId != null)
              Builder(
                builder: (context) {
                  final tokens = SubjectColorPalette.forSubject(
                    subjectId: sub.subjectId,
                    subjectName: sub.label,
                    indexMap: colorIndexMap,
                    brightness: scheme.brightness,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: _FilterPill(
                      label: sub.label.split(' · ').first,
                      dotColor: tokens.border,
                      isSelected: selectedSubjectId == sub.subjectId,
                      activeBg: tokens.background,
                      activeFg: tokens.title,
                      activeBorder: tokens.border,
                      onTap: () => onSelect(
                        selectedSubjectId == sub.subjectId
                            ? null
                            : sub.subjectId,
                      ),
                    ),
                  );
                },
              ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    this.dotColor,
    required this.isSelected,
    required this.activeBg,
    required this.activeFg,
    required this.activeBorder,
    required this.onTap,
  });

  final String label;
  final Color? dotColor;
  final bool isSelected;
  final Color activeBg;
  final Color activeFg;
  final Color activeBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: isSelected ? activeBg : scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: isSelected ? activeBorder : scheme.outlineVariant,
              width: isSelected ? 1.3 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? activeFg : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
