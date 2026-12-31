import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_stat_card.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../domain/attendance_models.dart';
import '../controllers/attendance_controller.dart';
import 'class_roll_call_screen.dart';

class AttendanceOverviewScreen extends ConsumerStatefulWidget {
  const AttendanceOverviewScreen({super.key});

  @override
  ConsumerState<AttendanceOverviewScreen> createState() =>
      _AttendanceOverviewScreenState();
}

class _AttendanceOverviewScreenState
    extends ConsumerState<AttendanceOverviewScreen> {
  int _activeTab = 0; // 0 = Overview, 1 = Students, 2 = Periods
  bool _showClassLedger = false;

  Future<void> _pickDate() async {
    final current = ref.read(attendanceOverviewProvider).selectedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked == null || !mounted) return;
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    await ref
        .read(attendanceOverviewProvider.notifier)
        .setDate(picked, yearId);
  }

  void _openClassRollCall(ClassRollCallStatus cls) {
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    final date = ref.read(attendanceOverviewProvider).selectedDate;
    if (yearId == null || yearId <= 0) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClassRollCallScreen(
          classStatus: cls,
          academicYearId: yearId,
          date: date,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final yearState = ref.watch(academicYearProvider);
    final state = ref.watch(attendanceOverviewProvider);
    final overview = state.overview;
    final scheme = Theme.of(context).colorScheme;
    final activeAccent =
        AppColors.readableAccent(scheme.primary, scheme.brightness);

    return RefreshIndicator(
      color: activeAccent,
      onRefresh: () async {
        final yearId = yearState.selectedYear?.academicYearId;
        if (yearId != null && yearId > 0) {
          await ref.read(attendanceOverviewProvider.notifier).load(yearId);
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md + 2,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance,
        ),
        children: [
          // Top pill tab strip: Overview / Students / Periods
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _SectionTabPill(
                  icon: Icons.pie_chart_outline_rounded,
                  label: 'Overview',
                  selected: _activeTab == 0,
                  onTap: () => setState(() => _activeTab = 0),
                ),
                const SizedBox(width: AppSpacing.sm),
                _SectionTabPill(
                  icon: Icons.groups_outlined,
                  label: 'Students',
                  selected: _activeTab == 1,
                  onTap: () => setState(() => _activeTab = 1),
                ),
                const SizedBox(width: AppSpacing.sm),
                _SectionTabPill(
                  icon: Icons.schedule_rounded,
                  label: 'Periods',
                  selected: _activeTab == 2,
                  onTap: () => setState(() => _activeTab = 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md + 2),

          if (_activeTab == 2)
            const ShamaEmptyState(
              icon: Icons.schedule_rounded,
              title: 'Period-wise Attendance',
              message:
                  'Select a class section from Students or Overview to mark period attendance when enabled for your school.',
            )
          else ...[
            // Daily Roll-Call header card matching reference screenshot
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md + 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.purpleBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                        ),
                        child: const Icon(
                          Icons.event_note_rounded,
                          color: AppColors.purple,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Roll-Call',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              formatDisplayDate(state.selectedDate),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _PickerChip(
                          label: yearState.selectedYear?.yearName ?? 'Year',
                          icon: Icons.keyboard_arrow_down_rounded,
                          onTap: null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: _PickerChip(
                          label: formatDisplayDate(state.selectedDate),
                          icon: Icons.calendar_today_outlined,
                          onTap: _pickDate,
                        ),
                      ),
                    ],
                  ),
                  if (overview != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        _FilterChipPill(
                          label: 'All (${overview.totalSections})',
                          selected: state.filter == RollCallFilter.all,
                          onTap: () => ref
                              .read(attendanceOverviewProvider.notifier)
                              .setFilter(RollCallFilter.all),
                        ),
                        _FilterChipPill(
                          label: 'Pending (${overview.pendingSections})',
                          dotColor: AppColors.warning,
                          selected: state.filter == RollCallFilter.pending,
                          onTap: () => ref
                              .read(attendanceOverviewProvider.notifier)
                              .setFilter(RollCallFilter.pending),
                        ),
                        _FilterChipPill(
                          label: 'Completed (${overview.completedSections})',
                          dotColor: AppColors.success,
                          selected: state.filter == RollCallFilter.completed,
                          onTap: () => ref
                              .read(attendanceOverviewProvider.notifier)
                              .setFilter(RollCallFilter.completed),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md + 2),

            if (state.isLoading && overview == null)
              const ShamaLoadingList(itemCount: 3, itemHeight: 100)
            else if (state.errorMessage != null)
              ShamaErrorState(
                title: 'Could not load attendance',
                message: state.errorMessage!,
                onRetry: () {
                  final yearId = yearState.selectedYear?.academicYearId;
                  if (yearId != null && yearId > 0) {
                    ref
                        .read(attendanceOverviewProvider.notifier)
                        .load(yearId);
                  }
                },
              )
            else if (overview == null)
              const ShamaEmptyState(
                icon: Icons.fact_check_outlined,
                title: 'No attendance data yet',
                message:
                    'Select an academic year and date to view live roll-call status.',
              )
            else ...[
              if (_activeTab == 0) ...[
                // 2x3 pastel KPI grid matching reference screenshot
                Row(
                  children: [
                    Expanded(
                      child: ShamaStatCard(
                        label: 'Total Enrolled',
                        value: '${overview.totalStudents}',
                        subtitle:
                            'Across ${overview.totalSections} class sections',
                        icon: Icons.school_outlined,
                        tone: ShamaStatTone.sky,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ShamaStatCard(
                        label: 'Roll-Call Status',
                        value:
                            '${overview.completedSections}/${overview.totalSections}',
                        subtitle: '${overview.pendingSections} Pending',
                        icon: Icons.pending_actions_rounded,
                        tone: overview.pendingSections > 0
                            ? ShamaStatTone.peach
                            : ShamaStatTone.mint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: ShamaStatCard(
                        label: 'Attendance Rate',
                        value: overview.markedStudents > 0
                            ? '${overview.attendancePercentage.toStringAsFixed(1)}%'
                            : 'Pending',
                        subtitle: overview.markedStudents > 0
                            ? '${overview.presentCount} present today'
                            : 'Awaiting submissions',
                        icon: Icons.access_time_rounded,
                        tone: ShamaStatTone.mint,
                        valueColor: overview.markedStudents == 0
                            ? AppColors.successText
                            : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ShamaStatCard(
                        label: 'Absentees',
                        value: '${overview.absentCount}',
                        subtitle: '${overview.absentCount} reported so far',
                        icon: Icons.person_outline_rounded,
                        tone: ShamaStatTone.rose,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: ShamaStatCard(
                        label: 'Late / Half-Day',
                        value:
                            '${overview.lateCount + overview.halfDayCount}',
                        subtitle:
                            '${overview.lateCount} Late • ${overview.halfDayCount} Half-Day',
                        icon: Icons.schedule_rounded,
                        tone: ShamaStatTone.amber,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: ShamaStatCard(
                        label: 'Staff On-Duty',
                        value:
                            '${overview.staffPresent} / ${overview.totalStaff}',
                        subtitle:
                            '${overview.staffOnLeave} Leave • ${overview.staffLate} Late',
                        icon: Icons.badge_outlined,
                        tone: ShamaStatTone.indigo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md + 2),
                ShamaButton(
                  label: _showClassLedger
                      ? 'Hide Class-wise Roll-Call'
                      : 'View Class-wise Roll-Call',
                  icon: Icons.calendar_today_outlined,
                  trailingIcon: _showClassLedger
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.chevron_right_rounded,
                  variant: ShamaButtonVariant.outlined,
                  expand: true,
                  onPressed: () =>
                      setState(() => _showClassLedger = !_showClassLedger),
                ),
              ],

              // Class-wise roll-call ledger list
              if (_activeTab == 1 || _showClassLedger) ...[
                const SizedBox(height: AppSpacing.lg),
                ShamaSectionHeader(
                  title:
                      'Class-wise Roll-Call (${state.filteredClasses.length})',
                ),
                const SizedBox(height: AppSpacing.sm),
                if (state.filteredClasses.isEmpty)
                  const ShamaEmptyState(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'No matching sections',
                    message:
                        'No class sections match the selected status filter for this date.',
                  )
                else
                  for (final cls in state.filteredClasses) ...[
                    _ClassRollCallRow(
                      status: cls,
                      onTap: () => _openClassRollCall(cls),
                    ),
                    const SizedBox(height: AppSpacing.sm + 2),
                  ],
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _SectionTabPill extends StatelessWidget {
  const _SectionTabPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.purple;

    return Material(
      color: selected ? AppColors.purpleBg : scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md + 2,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(
              color: selected
                  ? accent.withValues(alpha: 0.45)
                  : scheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? accent : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? accent : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerChip extends StatelessWidget {
  const _PickerChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkInput
              : AppColors.lightBg,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 12.5,
                    ),
              ),
            ),
            Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? scheme.primary.withValues(alpha: 0.1)
              : scheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected
                ? scheme.primary.withValues(alpha: 0.45)
                : scheme.outlineVariant,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 7,
                height: 7,
                decoration:
                    BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? scheme.primary : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassRollCallRow extends StatelessWidget {
  const _ClassRollCallRow({
    required this.status,
    required this.onTap,
  });

  final ClassRollCallStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ShamaCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: status.isMarked ? AppColors.successBg : AppColors.warningBg,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Icon(
              status.isMarked
                  ? Icons.check_circle_outline_rounded
                  : Icons.pending_actions_rounded,
              color: status.isMarked
                  ? AppColors.successText
                  : AppColors.warningText,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${status.className} - ${status.sectionName}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  status.classTeacherName?.isNotEmpty == true
                      ? '${status.classTeacherName} • ${status.totalStudents} students'
                      : '${status.totalStudents} students enrolled',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ShamaStatusBadge(
                label: status.isMarked ? 'Done' : 'Pending',
                variant: status.isMarked
                    ? ShamaBadgeVariant.active
                    : ShamaBadgeVariant.pending,
              ),
              const SizedBox(height: 4),
              Text(
                '${status.markedStudents}/${status.totalStudents}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
