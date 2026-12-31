import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../domain/portal_models.dart';

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const _dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

/// Shared attendance calendar + KPI summary view for Parent & Student.
class PortalAttendanceView extends StatelessWidget {
  const PortalAttendanceView({
    super.key,
    required this.summary,
    required this.onPrevMonth,
    required this.onNextMonth,
    this.headerWidget,
  });

  final PortalAttendanceSummary summary;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    final monthName = (summary.month >= 1 && summary.month <= 12)
        ? _monthNames[summary.month - 1]
        : '';
    final pctLabel = summary.attendancePct != null
        ? '${summary.attendancePct!.toStringAsFixed(1)}%'
        : '—';

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance,
      ),
      children: [
        if (headerWidget != null) ...[
          headerWidget!,
          const SizedBox(height: AppSpacing.md),
        ],
        ShamaCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onPrevMonth,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '$monthName ${summary.year}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                onPressed: onNextMonth,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                label: 'Rate',
                value: pctLabel,
                color: summary.attendancePct == null
                    ? AppColors.infoText
                    : (summary.attendancePct! >= 75
                        ? AppColors.successText
                        : AppColors.dangerText),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _MiniStat(
                label: 'Present',
                value: '${summary.presentDays}',
                color: AppColors.successText,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _MiniStat(
                label: 'Absent',
                value: '${summary.absentDays}',
                color: AppColors.dangerText,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _MiniStat(
                label: 'Late',
                value: '${summary.lateDays}',
                color: AppColors.warningText,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const ShamaSectionHeader(title: 'Daily Records'),
        const SizedBox(height: AppSpacing.sm),
        if (summary.records.isEmpty)
          const ShamaEmptyState(
            icon: Icons.event_busy_outlined,
            title: 'No attendance marked yet',
            message:
                'Daily records will appear here once attendance is taken for this month.',
          )
        else
          for (final rec in summary.records) ...[
            ShamaCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 2,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rec.date,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        if (rec.remarks.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            rec.remarks,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                  ShamaStatusBadge(
                    label: rec.status.toUpperCase(),
                    variant: _attendanceVariant(rec.status),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }

  ShamaBadgeVariant _attendanceVariant(String status) {
    final s = status.toUpperCase();
    if (s == 'PRESENT') return ShamaBadgeVariant.active;
    if (s == 'ABSENT') return ShamaBadgeVariant.danger;
    if (s == 'LATE' || s == 'HALFDAY') return ShamaBadgeVariant.pending;
    if (s == 'LEAVE' || s == 'HOLIDAY') return ShamaBadgeVariant.info;
    return ShamaBadgeVariant.neutral;
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ShamaCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.sm + 2,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

/// Shared Fees summary + Dues + Receipts list.
class PortalFeesView extends StatelessWidget {
  const PortalFeesView({
    super.key,
    required this.fees,
    this.headerWidget,
  });

  final PortalFeesSummary fees;
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance,
      ),
      children: [
        if (headerWidget != null) ...[
          headerWidget!,
          const SizedBox(height: AppSpacing.md),
        ],
        Row(
          children: [
            Expanded(
              child: ShamaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Pending',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatInr(fees.totalPending),
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: fees.totalPending > 0
                                    ? AppColors.warningText
                                    : AppColors.successText,
                              ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ShamaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Overdue',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatInr(fees.totalOverdue),
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: fees.totalOverdue > 0
                                    ? AppColors.dangerText
                                    : AppColors.successText,
                              ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        const ShamaSectionHeader(title: 'Fee Dues'),
        const SizedBox(height: AppSpacing.sm),
        if (fees.dues.isEmpty)
          const ShamaEmptyState(
            icon: Icons.verified_outlined,
            title: 'No fee dues found',
            message: 'All fee heads are clear or not yet assigned.',
          )
        else
          for (final due in fees.dues) ...[
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          due.feeHeadName,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Due: ${due.dueDate}  •  Total: ${formatInr(due.totalAmount)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatInr(due.balanceAmount),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 4),
                      ShamaStatusBadge(
                        label: due.isOverdue ? 'OVERDUE' : due.status,
                        variant: due.isOverdue
                            ? ShamaBadgeVariant.danger
                            : (due.status == 'PAID'
                                ? ShamaBadgeVariant.active
                                : ShamaBadgeVariant.pending),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        const SizedBox(height: AppSpacing.lg),
        const ShamaSectionHeader(title: 'Payment Receipts'),
        const SizedBox(height: AppSpacing.sm),
        if (fees.receipts.isEmpty)
          const ShamaEmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No receipts yet',
            message: 'Completed fee payments will show up here.',
          )
        else
          for (final r in fees.receipts) ...[
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.successText,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.receiptNo,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          '${r.paymentDate}  •  ${r.paymentMode}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatInr(r.netAmount),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.successText,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

/// Shared Homework list (Student mode passes `onSubmit`).
class PortalHomeworkListView extends StatelessWidget {
  const PortalHomeworkListView({
    super.key,
    required this.items,
    this.onSubmit,
    this.headerWidget,
  });

  final List<PortalHomeworkItem> items;
  final ValueChanged<PortalHomeworkItem>? onSubmit;
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance,
      ),
      children: [
        if (headerWidget != null) ...[
          headerWidget!,
          const SizedBox(height: AppSpacing.md),
        ],
        if (items.isEmpty)
          const ShamaEmptyState(
            icon: Icons.menu_book_outlined,
            title: 'No homework assigned',
            message: 'New class assignments will appear here.',
          )
        else
          for (final hw in items) ...[
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          hw.subjectName.isEmpty ? 'Homework' : hw.subjectName,
                          style: Theme.of(context)
                              .textTheme
                              .labelMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      ShamaStatusBadge(
                        label: hw.status,
                        variant:
                            hw.status == 'SUBMITTED' || hw.status == 'GRADED'
                                ? ShamaBadgeVariant.active
                                : (hw.status == 'LATE'
                                    ? ShamaBadgeVariant.danger
                                    : ShamaBadgeVariant.pending),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    hw.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (hw.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      hw.description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    [
                      if (hw.dueDate.isNotEmpty) 'Due: ${hw.dueDate}',
                      if (hw.teacherName.isNotEmpty) hw.teacherName,
                    ].join('  •  '),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (hw.grade.isNotEmpty || hw.remarks.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      [
                        if (hw.grade.isNotEmpty) 'Grade: ${hw.grade}',
                        if (hw.remarks.isNotEmpty) hw.remarks,
                      ].join(' — '),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.successText,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                  if (onSubmit != null && hw.status != 'GRADED') ...[
                    const SizedBox(height: AppSpacing.sm),
                    ShamaButton(
                      label: hw.status == 'SUBMITTED'
                          ? 'Update Submission'
                          : 'Submit Homework',
                      icon: Icons.upload_file_rounded,
                      isCompact: true,
                      variant: hw.status == 'SUBMITTED'
                          ? ShamaButtonVariant.outlined
                          : ShamaButtonVariant.primary,
                      onPressed: () => onSubmit!(hw),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

/// Shared Weekly Timetable view with day chips.
class PortalTimetableView extends StatefulWidget {
  const PortalTimetableView({
    super.key,
    required this.data,
    this.headerWidget,
  });

  final PortalTimetableData data;
  final Widget? headerWidget;

  @override
  State<PortalTimetableView> createState() => _PortalTimetableViewState();
}

class _PortalTimetableViewState extends State<PortalTimetableView> {
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final wd = DateTime.now().weekday;
    _selectedDay = wd >= 1 && wd <= 6 ? wd : 1;
  }

  @override
  Widget build(BuildContext context) {
    final dayEntries = widget.data.schedule
        .where((e) => e.dayOfWeek == _selectedDay)
        .toList()
      ..sort((a, b) => a.periodNo.compareTo(b.periodNo));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance,
      ),
      children: [
        if (widget.headerWidget != null) ...[
          widget.headerWidget!,
          const SizedBox(height: AppSpacing.md),
        ],
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _dayLabels.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
            itemBuilder: (ctx, idx) {
              final day = idx + 1;
              final selected = day == _selectedDay;
              return ChoiceChip(
                label: Text(_dayLabels[idx]),
                selected: selected,
                onSelected: (_) => setState(() => _selectedDay = day),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (dayEntries.isEmpty)
          const ShamaEmptyState(
            icon: Icons.event_available_outlined,
            title: 'No periods scheduled',
            message: 'There are no classes scheduled for the selected day.',
          )
        else
          for (final p in dayEntries) ...[
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              backgroundColor: p.isBreak
                  ? AppColors.warningBg.withValues(alpha: 0.45)
                  : null,
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      p.isBreak ? 'BRK' : 'P${p.periodNo}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: p.isBreak
                                ? AppColors.warningText
                                : Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.subjectName.isEmpty
                              ? (p.isBreak ? 'Break' : 'Period ${p.periodNo}')
                              : p.subjectName,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            if (p.startTime.isNotEmpty || p.endTime.isNotEmpty)
                              '${p.startTime} - ${p.endTime}',
                            if (p.teacherName.isNotEmpty) p.teacherName,
                            if (p.roomNo.isNotEmpty) 'Room ${p.roomNo}',
                          ].join('  •  '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

/// Shared Exam Results view (expandable subject breakdown).
class PortalResultsView extends StatelessWidget {
  const PortalResultsView({
    super.key,
    required this.results,
    this.headerWidget,
  });

  final List<PortalExamResult> results;
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance,
      ),
      children: [
        if (headerWidget != null) ...[
          headerWidget!,
          const SizedBox(height: AppSpacing.md),
        ],
        if (results.isEmpty)
          const ShamaEmptyState(
            icon: Icons.assignment_outlined,
            title: 'No published results yet',
            message: 'Results will appear here once published by the school.',
          )
        else
          for (final r in results) ...[
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(top: AppSpacing.sm),
                title: Text(
                  r.examName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                subtitle: Text(
                  '${r.totalMarksObtained.toStringAsFixed(0)} / ${r.totalMaxMarks.toStringAsFixed(0)}  •  ${r.percentage.toStringAsFixed(1)}%'
                  '${r.grade.isNotEmpty ? '  •  Grade ${r.grade}' : ''}'
                  '${r.rankInClass != null ? '  •  Rank #${r.rankInClass}' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                children: [
                  for (final s in r.subjects)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.subjectName,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          Text(
                            '${s.totalMarks.toStringAsFixed(0)}/${s.maxMarks.toStringAsFixed(0)}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          ShamaStatusBadge(
                            label: s.grade.isNotEmpty
                                ? s.grade
                                : (s.isPassed ? 'PASS' : 'FAIL'),
                            variant: s.isPassed
                                ? ShamaBadgeVariant.active
                                : ShamaBadgeVariant.danger,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

/// Shared Notices & Circulars list.
class PortalNoticesListView extends StatelessWidget {
  const PortalNoticesListView({
    super.key,
    required this.notices,
    this.headerWidget,
  });

  final List<PortalNoticeItem> notices;
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance,
      ),
      children: [
        if (headerWidget != null) ...[
          headerWidget!,
          const SizedBox(height: AppSpacing.md),
        ],
        if (notices.isEmpty)
          const ShamaEmptyState(
            icon: Icons.campaign_outlined,
            title: 'No notices published',
            message: 'School announcements and circulars will appear here.',
          )
        else
          for (final n in notices) ...[
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          n.title,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      ShamaStatusBadge(
                        label: n.priority,
                        variant: n.priority == 'URGENT' || n.priority == 'HIGH'
                            ? ShamaBadgeVariant.danger
                            : ShamaBadgeVariant.info,
                      ),
                    ],
                  ),
                  if (n.content.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      n.content,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  if (n.publishDate.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      n.publishDate,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

/// Shared Leaves list (with optional cancel callback for pending Parent leaves).
class PortalLeavesListView extends StatelessWidget {
  const PortalLeavesListView({
    super.key,
    required this.leaves,
    this.onCancel,
    this.headerWidget,
  });

  final List<PortalLeaveItem> leaves;
  final ValueChanged<PortalLeaveItem>? onCancel;
  final Widget? headerWidget;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance,
      ),
      children: [
        if (headerWidget != null) ...[
          headerWidget!,
          const SizedBox(height: AppSpacing.md),
        ],
        if (leaves.isEmpty)
          const ShamaEmptyState(
            icon: Icons.beach_access_outlined,
            title: 'No leave applications',
            message: 'Submitted leave requests will appear here.',
          )
        else
          for (final l in leaves) ...[
            ShamaCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${l.startDate} to ${l.endDate}',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                      ShamaStatusBadge(
                        label: l.status,
                        variant: l.status == 'APPROVED'
                            ? ShamaBadgeVariant.active
                            : (l.status == 'REJECTED' || l.status == 'CANCELLED'
                                ? ShamaBadgeVariant.danger
                                : ShamaBadgeVariant.pending),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l.leaveType}  •  ${l.reason}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (l.reviewRemarks.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Remarks: ${l.reviewRemarks}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ],
                  if (onCancel != null && l.status == 'PENDING') ...[
                    const SizedBox(height: AppSpacing.sm),
                    ShamaButton(
                      label: 'Cancel Request',
                      isCompact: true,
                      variant: ShamaButtonVariant.outlined,
                      onPressed: () => onCancel!(l),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

/// Reusable bottom sheet for applying student leave (used by both Parent & Student).
Future<({DateTime start, DateTime end, String type, String reason})?>
    showPortalApplyLeaveSheet(BuildContext context) {
  return showModalBottomSheet<
      ({DateTime start, DateTime end, String type, String reason})>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => const _ApplyLeaveSheetContent(),
  );
}

class _ApplyLeaveSheetContent extends StatefulWidget {
  const _ApplyLeaveSheetContent();

  @override
  State<_ApplyLeaveSheetContent> createState() =>
      _ApplyLeaveSheetContentState();
}

class _ApplyLeaveSheetContentState extends State<_ApplyLeaveSheetContent> {
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now();
  String _leaveType = 'CASUAL';
  final _reasonCtrl = TextEditingController();

  @override
  void dispose() {
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now().add(const Duration(days: 180)),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) _endDate = _startDate;
      } else {
        _endDate = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Apply Leave',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              value: _leaveType,
              decoration: const InputDecoration(labelText: 'Leave Type'),
              items: const [
                DropdownMenuItem(value: 'CASUAL', child: Text('Casual Leave')),
                DropdownMenuItem(value: 'SICK', child: Text('Sick Leave')),
                DropdownMenuItem(value: 'FAMILY', child: Text('Family Event')),
                DropdownMenuItem(value: 'OTHER', child: Text('Other')),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _leaveType = v);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(true),
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text('From: ${formatDisplayDate(_startDate)}'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(false),
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text('To: ${formatDisplayDate(_endDate)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason',
                hintText: 'Brief reason for leave...',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ShamaButton(
              label: 'Submit Request',
              onPressed: () {
                final reason = _reasonCtrl.text.trim();
                if (reason.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a reason.')),
                  );
                  return;
                }
                Navigator.of(context).pop((
                  start: _startDate,
                  end: _endDate,
                  type: _leaveType,
                  reason: reason,
                ));
              },
            ),
          ],
        ),
      ),
    );
  }
}
