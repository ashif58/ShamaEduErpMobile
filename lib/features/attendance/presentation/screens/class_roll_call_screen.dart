import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_app_bar.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_search_bar.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../data/attendance_repository.dart';
import '../../domain/attendance_models.dart';
import '../controllers/attendance_controller.dart';

/// Reusable roll-call roster and 1-tap save view.
/// Can be embedded directly inside the Attendance tab or wrapped inside
/// [ClassRollCallScreen] when pushed as a standalone route.
class ClassRollCallSheet extends ConsumerStatefulWidget {
  const ClassRollCallSheet({
    super.key,
    required this.classStatus,
    required this.academicYearId,
    required this.date,
    this.headerWidget,
    this.onSaved,
    this.bottomBarClearance = 0,
  });

  final ClassRollCallStatus classStatus;
  final int academicYearId;
  final DateTime date;
  final Widget? headerWidget;
  final VoidCallback? onSaved;
  final double bottomBarClearance;

  @override
  ConsumerState<ClassRollCallSheet> createState() =>
      _ClassRollCallSheetState();
}

class _ClassRollCallSheetState extends ConsumerState<ClassRollCallSheet> {
  List<AttendanceSheetStudent> _students = const [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isDirty = false;
  bool _justSaved = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSheet();
  }

  @override
  void didUpdateWidget(covariant ClassRollCallSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    final classChanged =
        oldWidget.classStatus.classId != widget.classStatus.classId ||
            oldWidget.classStatus.sectionId != widget.classStatus.sectionId;
    final dateChanged = oldWidget.date.year != widget.date.year ||
        oldWidget.date.month != widget.date.month ||
        oldWidget.date.day != widget.date.day;
    final yearChanged = oldWidget.academicYearId != widget.academicYearId;

    if (classChanged || dateChanged || yearChanged) {
      _searchQuery = '';
      _isDirty = false;
      _justSaved = false;
      _loadSheet();
    }
  }

  Future<void> _loadSheet() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _justSaved = false;
    });
    try {
      final list =
          await ref.read(attendanceRepositoryProvider).fetchStudentSheet(
                classId: widget.classStatus.classId,
                sectionId: widget.classStatus.sectionId,
                academicYearId: widget.academicYearId,
                date: widget.date,
              );
      if (!mounted) return;
      setState(() {
        _students = list;
        _isLoading = false;
        _isDirty = false;
      });
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = err.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Could not load class roster.';
      });
    }
  }

  void _setStatus(int studentId, String status) {
    setState(() {
      _students = [
        for (final s in _students)
          s.studentId == studentId ? s.copyWith(status: status) : s,
      ];
      _isDirty = true;
      _justSaved = false;
    });
  }

  void _markAllPresent() {
    setState(() {
      _students = [
        for (final s in _students) s.copyWith(status: 'Present'),
      ];
      _isDirty = true;
      _justSaved = false;
    });
  }

  Future<void> _submit() async {
    if (_students.isEmpty || _isSaving) return;

    final present = _students.where((s) => s.status == 'Present').length;
    final absent = _students.where((s) => s.status == 'Absent').length;
    final late = _students.where((s) => s.status == 'Late').length;
    final halfDay = _students.where((s) => s.status == 'HalfDay').length;

    setState(() => _isSaving = true);
    try {
      await ref.read(attendanceRepositoryProvider).markStudentAttendance(
            classId: widget.classStatus.classId,
            sectionId: widget.classStatus.sectionId,
            academicYearId: widget.academicYearId,
            date: widget.date,
            students: _students,
          );
      if (!mounted) return;
      await ref
          .read(attendanceOverviewProvider.notifier)
          .load(widget.academicYearId);
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _isDirty = false;
        _justSaved = true;
      });

      final summaryParts = [
        '$present P',
        '$absent A',
        if (late > 0) '$late L',
        if (halfDay > 0) '$halfDay H',
      ];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Attendance saved · ${summaryParts.join(', ')}'),
        ),
      );
      widget.onSaved?.call();
    } on ApiException catch (err) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err.message)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save attendance. Try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _searchQuery.trim().toLowerCase();
    final filtered = query.isEmpty
        ? _students
        : _students
            .where(
              (s) =>
                  s.studentName.toLowerCase().contains(query) ||
                  (s.rollNo?.toLowerCase().contains(query) ?? false) ||
                  (s.admissionNo?.toLowerCase().contains(query) ?? false),
            )
            .toList();

    final presentCount = _students.where((s) => s.status == 'Present').length;
    final absentCount = _students.where((s) => s.status == 'Absent').length;
    final lateCount = _students.where((s) => s.status == 'Late').length;
    final halfDayCount = _students.where((s) => s.status == 'HalfDay').length;

    return Column(
      children: [
        if (widget.headerWidget != null) widget.headerWidget!,
        if (_isLoading)
          const Expanded(
            child: ShamaLoadingIndicator(label: 'Loading student roster...'),
          )
        else if (_errorMessage != null)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ShamaErrorState(
                title: 'Could not load roster',
                message: _errorMessage!,
                onRetry: _loadSheet,
              ),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xs + 2,
            ),
            child: Column(
              children: [
                ShamaSearchBar(
                  hintText: 'Search student name or roll no...',
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    _CountPill(
                      label: 'P: $presentCount',
                      color: isDark
                          ? const Color(0xFF4ADE80)
                          : AppColors.successText,
                      bg: isDark
                          ? const Color(0xFF142B1E)
                          : AppColors.successBg,
                    ),
                    const SizedBox(width: 6),
                    _CountPill(
                      label: 'A: $absentCount',
                      color: isDark
                          ? const Color(0xFFFB7185)
                          : AppColors.dangerText,
                      bg: isDark
                          ? const Color(0xFF2B161B)
                          : AppColors.dangerBg,
                    ),
                    const SizedBox(width: 6),
                    _CountPill(
                      label: 'L: $lateCount',
                      color: isDark
                          ? const Color(0xFFFBBF24)
                          : AppColors.warningText,
                      bg: isDark
                          ? const Color(0xFF282012)
                          : AppColors.warningBg,
                    ),
                    if (halfDayCount > 0) ...[
                      const SizedBox(width: 6),
                      _CountPill(
                        label: 'H: $halfDayCount',
                        color: AppColors.purple,
                        bg: AppColors.purple.withValues(alpha: 0.14),
                      ),
                    ],
                    const Spacer(),
                    ShamaButton(
                      label: 'All Present',
                      icon: Icons.done_all_rounded,
                      variant: ShamaButtonVariant.outlined,
                      isCompact: true,
                      onPressed: _markAllPresent,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: ShamaEmptyState(
                      icon: Icons.person_off_outlined,
                      title: 'No students found',
                      message:
                          'No active students match your search for this section.',
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadSheet,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.xs,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final s = filtered[index];
                        return ShamaCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm + 4,
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: scheme.primary
                                    .withValues(alpha: 0.12),
                                child: Text(
                                  s.rollNo?.isNotEmpty == true
                                      ? s.rollNo!
                                      : '${index + 1}',
                                  style: AppTypography.tabular(
                                    TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm + 4),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.studentName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    if (s.admissionNo?.isNotEmpty == true)
                                      Text(
                                        'Adm: ${s.admissionNo}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall,
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              _StatusToggle(
                                label: 'P',
                                selected: s.status == 'Present',
                                color: AppColors.successText,
                                onTap: () =>
                                    _setStatus(s.studentId, 'Present'),
                              ),
                              const SizedBox(width: 4),
                              _StatusToggle(
                                label: 'A',
                                selected: s.status == 'Absent',
                                color: AppColors.dangerText,
                                onTap: () => _setStatus(s.studentId, 'Absent'),
                              ),
                              const SizedBox(width: 4),
                              _StatusToggle(
                                label: 'L',
                                selected: s.status == 'Late',
                                color: AppColors.warningText,
                                onTap: () => _setStatus(s.studentId, 'Late'),
                              ),
                              const SizedBox(width: 4),
                              _StatusToggle(
                                label: 'H',
                                selected: s.status == 'HalfDay',
                                color: AppColors.purple,
                                onTap: () =>
                                    _setStatus(s.studentId, 'HalfDay'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ),
          _StickySaveBar(
            present: presentCount,
            absent: absentCount,
            late: lateCount,
            halfDay: halfDayCount,
            isSaving: _isSaving,
            justSaved: _justSaved && !_isDirty,
            hasStudents: _students.isNotEmpty,
            bottomClearance: widget.bottomBarClearance,
            onSave: _submit,
          ),
        ],
      ],
    );
  }
}

/// Full-screen pushed route wrapping [ClassRollCallSheet].
class ClassRollCallScreen extends ConsumerWidget {
  const ClassRollCallScreen({
    super.key,
    required this.classStatus,
    required this.academicYearId,
    required this.date,
    this.onSaved,
  });

  final ClassRollCallStatus classStatus;
  final int academicYearId;
  final DateTime date;
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subtitle = formatDisplayDate(date);
    final title = classStatus.sectionName.trim().isNotEmpty
        ? '${classStatus.className} - ${classStatus.sectionName}'
        : classStatus.className;

    return Scaffold(
      appBar: ShamaAppBar(
        title: title,
        subtitle: subtitle,
        showBackButton: true,
      ),
      body: ClassRollCallSheet(
        classStatus: classStatus,
        academicYearId: academicYearId,
        date: date,
        onSaved: () {
          onSaved?.call();
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }
}

class _StickySaveBar extends StatelessWidget {
  const _StickySaveBar({
    required this.present,
    required this.absent,
    required this.late,
    required this.halfDay,
    required this.isSaving,
    required this.justSaved,
    required this.hasStudents,
    required this.bottomClearance,
    required this.onSave,
  });

  final int present;
  final int absent;
  final int late;
  final int halfDay;
  final bool isSaving;
  final bool justSaved;
  final bool hasStudents;
  final double bottomClearance;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = context.brand;
    final total = present + absent + late + halfDay;

    final parts = [
      '$present P',
      '$absent A',
      if (late > 0) '$late L',
      if (halfDay > 0) '$halfDay H',
    ];

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm + 2,
        AppSpacing.lg,
        (bottomClearance > 0 ? bottomClearance : AppSpacing.sm + 4),
      ),
      child: SafeArea(
        top: false,
        bottom: bottomClearance == 0,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    parts.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.tabular(
                      Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  Text(
                    justSaved
                        ? 'Saved for today'
                        : '$total student${total == 1 ? '' : 's'} ready to save',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: justSaved
                              ? AppColors.successText
                              : scheme.onSurfaceVariant,
                          fontWeight:
                              justSaved ? FontWeight.w600 : FontWeight.w400,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            FilledButton.icon(
              onPressed: (!hasStudents || isSaving) ? null : onSave,
              icon: isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      justSaved
                          ? Icons.check_circle_rounded
                          : Icons.check_rounded,
                      size: 18,
                    ),
              label: Text(
                isSaving ? 'Saving...' : (justSaved ? 'Saved' : 'Save'),
              ),
              style: FilledButton.styleFrom(
                backgroundColor:
                    justSaved ? AppColors.success : brand.brandStrong,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({
    required this.label,
    required this.color,
    required this.bg,
  });

  final String label;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppTypography.tabular(
          TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _StatusToggle extends StatelessWidget {
  const _StatusToggle({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 31,
        height: 31,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? color : color.withValues(alpha: 0.25),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: selected ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}
