import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../attendance/domain/attendance_models.dart';
import '../../../attendance/presentation/screens/class_roll_call_screen.dart';
import '../../domain/teacher_models.dart';
import '../controllers/teacher_controller.dart';

class TeacherAttendanceScreen extends ConsumerStatefulWidget {
  const TeacherAttendanceScreen({super.key});

  @override
  ConsumerState<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState
    extends ConsumerState<TeacherAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  TeacherClassSection? _overrideSection;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 7)),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedDate = picked);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dateLabel() {
    final now = DateTime.now();
    if (_isSameDay(_selectedDate, now)) {
      return 'Today · ${formatDisplayDate(_selectedDate)}';
    }
    return formatDisplayDate(_selectedDate);
  }

  TeacherClassSection? _resolveDefaultSection(TeacherScope scope) {
    if (_overrideSection != null) {
      final stillAuthorized = scope.authorizedClassSections.any(
        (s) =>
            s.classId == _overrideSection!.classId &&
            s.sectionId == _overrideSection!.sectionId,
      );
      if (stillAuthorized) return _overrideSection;
    }

    if (scope.isClassTeacher) {
      for (final s in scope.authorizedClassSections) {
        if (s.isClassTeacher) return s;
      }
      if (scope.classTeacherOfClassId != null &&
          scope.classTeacherOfClassId! > 0) {
        return TeacherClassSection(
          classId: scope.classTeacherOfClassId!,
          className: scope.classTeacherClassName ?? 'Class',
          sectionId: scope.classTeacherOfSectionId ?? 0,
          sectionName: scope.classTeacherSectionName ?? '',
          isClassTeacher: true,
        );
      }
    }

    if (scope.authorizedClassSections.length == 1) {
      return scope.authorizedClassSections.first;
    }

    return null;
  }

  Future<void> _showClassSwitcher(
    List<TeacherClassSection> sections,
    TeacherClassSection current,
  ) async {
    final selected = await showModalBottomSheet<TeacherClassSection>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Switch Class',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final cls in sections)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    leading: Icon(
                      cls.isClassTeacher
                          ? Icons.star_rounded
                          : Icons.class_outlined,
                      color: cls.isClassTeacher
                          ? AppColors.successText
                          : scheme.primary,
                    ),
                    title: Text(
                      cls.displayLabel,
                      style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    subtitle: Text(
                      cls.isClassTeacher
                          ? 'Class Teacher'
                          : '${cls.subjectIds.length} subject(s)',
                    ),
                    trailing: (cls.classId == current.classId &&
                            cls.sectionId == current.sectionId)
                        ? Icon(Icons.check_rounded, color: scheme.primary)
                        : null,
                    onTap: () => Navigator.of(ctx).pop(cls),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !mounted) return;
    setState(() => _overrideSection = selected);
  }

  void _openRollCallRoute(TeacherClassSection cls) {
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    if (yearId == null || yearId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No active academic year selected.'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClassRollCallScreen(
          classStatus: ClassRollCallStatus(
            classId: cls.classId,
            className: cls.className,
            sectionId: cls.sectionId,
            sectionName: cls.sectionName,
          ),
          academicYearId: yearId,
          date: _selectedDate,
          onSaved: () => ref.invalidate(classTeacherDashboardProvider),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scopeAsync = ref.watch(teacherScopeProvider);
    final yearId = ref.watch(
      academicYearProvider.select((s) => s.selectedYear?.academicYearId),
    );
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return scopeAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: ShamaLoadingList(itemCount: 5, itemHeight: 68),
      ),
      error: (err, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ShamaErrorState(
          title: 'Could not load classes',
          message: err.toString(),
          onRetry: () => ref.invalidate(teacherScopeProvider),
        ),
      ),
      data: (scope) {
        if (scope == null ||
            (scope.authorizedClassSections.isEmpty && !scope.isClassTeacher)) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.bottomBarClearance,
            ),
            children: const [
              ShamaEmptyState(
                icon: Icons.groups_outlined,
                title: 'No classes assigned yet',
                message:
                    'Once an administrator assigns you as a class or subject teacher, your roll-call sheets will appear here.',
              ),
            ],
          );
        }

        final activeSection = _resolveDefaultSection(scope);

        // Class Teacher or single-class Subject Teacher: open student list directly!
        if (activeSection != null) {
          if (yearId == null || yearId <= 0) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: ShamaEmptyState(
                icon: Icons.calendar_month_outlined,
                title: 'No active academic year',
                message:
                    'Select an academic year to load and mark student attendance.',
              ),
            );
          }

          final hasMultipleClasses = scope.authorizedClassSections.length > 1;

          return ClassRollCallSheet(
            classStatus: ClassRollCallStatus(
              classId: activeSection.classId,
              className: activeSection.className,
              sectionId: activeSection.sectionId,
              sectionName: activeSection.sectionName,
            ),
            academicYearId: yearId,
            date: _selectedDate,
            bottomBarClearance: AppSpacing.bottomBarClearance,
            onSaved: () => ref.invalidate(classTeacherDashboardProvider),
            headerWidget: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm + 2,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: hasMultipleClasses
                          ? () => _showClassSwitcher(
                                scope.authorizedClassSections,
                                activeSection,
                              )
                          : null,
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                activeSection.displayLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (hasMultipleClasses) ...[
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  InkWell(
                    onTap: _pickDate,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: context.brand.brandSoftBg,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_rounded,
                            size: 13,
                            color: context.brand.brandAccent,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _dateLabel(),
                            style: AppTypography.tabular(
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: context.brand.brandAccent,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Subject Teacher with 2+ classes: show clean class picker list
        return RefreshIndicator(
          color: accent,
          onRefresh: () async {
            ref.invalidate(teacherScopeProvider);
            await ref.read(teacherScopeProvider.future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.bottomBarClearance,
            ),
            children: [
              ShamaCard(
                onTap: _pickDate,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm + 4,
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 18, color: accent),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Attendance Date',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                          ),
                          Text(
                            _dateLabel(),
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Change',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const ShamaSectionHeader(title: 'Select a Class'),
              const SizedBox(height: AppSpacing.sm),
              for (final cls in scope.authorizedClassSections)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ShamaCard(
                    onTap: () => _openRollCallRoute(cls),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: cls.isClassTeacher
                                ? AppColors.successBg
                                : context.brand.brandSoftBg,
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                          ),
                          child: Icon(
                            Icons.event_available_rounded,
                            color: cls.isClassTeacher
                                ? AppColors.successText
                                : context.brand.brandAccent,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                cls.displayLabel,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${cls.subjectIds.length} subject(s) • Tap to mark roll-call',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
