import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../domain/teacher_models.dart';

/// High-density, decision-oriented Class Teacher summary card replacing
/// the tall 2x2 pastel grid. Displays honest zero/unmarked/marked states
/// strictly from database values.
class TeacherClassStatusCard extends StatelessWidget {
  const TeacherClassStatusCard({
    super.key,
    required this.className,
    required this.data,
    required this.onMarkAttendance,
    required this.onOpenExams,
  });

  final String className;
  final ClassTeacherDashboardData data;
  final VoidCallback onMarkAttendance;
  final VoidCallback onOpenExams;

  @override
  Widget build(BuildContext context) {
    final att = data.attendanceToday;
    final scheme = Theme.of(context).colorScheme;
    final brand = context.brand;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasStudents = att.totalStudents > 0;
    final isMarked = att.isMarked;

    final sectionTitle =
        className.isNotEmpty ? 'My Class · $className' : 'My Class';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShamaSectionHeader(
          title: sectionTitle,
          actionLabel: hasStudents && isMarked ? 'Edit' : null,
          onAction: hasStudents && isMarked ? onMarkAttendance : null,
        ),
        const SizedBox(height: AppSpacing.xs + 2),
        ShamaCard(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!hasStudents)
                _EmptyEnrollmentRow(className: className)
              else if (!isMarked)
                _UnmarkedAttendanceRow(
                  totalStudents: att.totalStudents,
                  onMarkAttendance: onMarkAttendance,
                )
              else
                _MarkedAttendanceSummary(att: att),
              if (data.upcomingExams.isNotEmpty ||
                  data.defaultersCount > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Divider(height: 1, color: scheme.outlineVariant),
                const SizedBox(height: AppSpacing.sm + 2),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs + 2,
                  children: [
                    if (data.upcomingExams.isNotEmpty)
                      _MetaChip(
                        icon: Icons.assignment_outlined,
                        label: _formatNextExamLabel(data.upcomingExams.first),
                        bg: isDark
                            ? const Color(0xFF282012)
                            : AppColors.warningBg,
                        fg: isDark
                            ? const Color(0xFFFBBF24)
                            : AppColors.warningText,
                        onTap: onOpenExams,
                      ),
                    if (data.defaultersCount > 0)
                      _MetaChip(
                        icon: Icons.receipt_long_outlined,
                        label:
                            '${data.defaultersCount} pending fee${data.defaultersCount == 1 ? '' : 's'}',
                        bg: isDark
                            ? const Color(0xFF2B161B)
                            : AppColors.dangerBg,
                        fg: isDark
                            ? const Color(0xFFFB7185)
                            : AppColors.dangerText,
                      ),
                    if (data.upcomingExams.length > 1)
                      _MetaChip(
                        icon: Icons.calendar_month_outlined,
                        label: '+${data.upcomingExams.length - 1} more exams',
                        bg: brand.brandSoftBg,
                        fg: brand.brandAccent,
                        onTap: onOpenExams,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _formatNextExamLabel(ClassTeacherUpcomingExam exam) {
    final parts = <String>[
      if (exam.examName.trim().isNotEmpty) exam.examName.trim(),
      if (exam.subjectName.trim().isNotEmpty) exam.subjectName.trim(),
      if (exam.examDate.trim().isNotEmpty) _shortDate(exam.examDate.trim()),
    ];
    return parts.isEmpty ? 'Upcoming exam' : parts.join(' · ');
  }

  String _shortDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw.split('T').first;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${parsed.day} ${months[parsed.month - 1]}';
  }
}

class _EmptyEnrollmentRow extends StatelessWidget {
  const _EmptyEnrollmentRow({required this.className});

  final String className;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: scheme.outlineVariant.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Icon(
            Icons.groups_outlined,
            size: 19,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'No students enrolled yet',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                className.isNotEmpty
                    ? 'Students assigned to $className will appear here.'
                    : 'Students assigned to your section will appear here.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UnmarkedAttendanceRow extends StatelessWidget {
  const _UnmarkedAttendanceRow({
    required this.totalStudents,
    required this.onMarkAttendance,
  });

  final int totalStudents;
  final VoidCallback onMarkAttendance;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFFFBBF24) : AppColors.warningText;

    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF282012) : AppColors.warningBg,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Icon(Icons.pending_actions_rounded, size: 20, color: accent),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Attendance not marked',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                '$totalStudents student${totalStudents == 1 ? '' : 's'} pending attendance',
                style: AppTypography.tabular(
                  Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        FilledButton(
          onPressed: onMarkAttendance,
          style: FilledButton.styleFrom(
            backgroundColor: context.brand.brandStrong,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          child: const Text('Mark'),
        ),
      ],
    );
  }
}

class _MarkedAttendanceSummary extends StatelessWidget {
  const _MarkedAttendanceSummary({required this.att});

  final ClassTeacherAttendanceKpi att;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final total = att.totalStudents > 0
        ? att.totalStudents
        : (att.present + att.absent + att.late);
    final safeTotal = total > 0 ? total : 1;

    final presentColor = isDark ? const Color(0xFF4ADE80) : AppColors.success;
    final lateColor = isDark ? const Color(0xFFFBBF24) : AppColors.warning;
    final absentColor = isDark ? const Color(0xFFFB7185) : AppColors.danger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _MetricCell(
              label: 'Present',
              value: '${att.present}',
              valueColor:
                  isDark ? const Color(0xFF4ADE80) : AppColors.successText,
            ),
            _MetricCell(
              label: 'Absent',
              value: '${att.absent}',
              valueColor:
                  isDark ? const Color(0xFFFB7185) : AppColors.dangerText,
            ),
            _MetricCell(
              label: 'Late',
              value: '${att.late}',
              valueColor:
                  isDark ? const Color(0xFFFBBF24) : AppColors.warningText,
            ),
            _MetricCell(
              label: 'Rate',
              value: '${att.presentPct.toStringAsFixed(0)}%',
              valueColor: scheme.onSurface,
              alignEnd: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: 7,
            child: Row(
              children: [
                if (att.present > 0)
                  Flexible(
                    flex: att.present,
                    child: Container(color: presentColor),
                  ),
                if (att.late > 0)
                  Flexible(
                    flex: att.late,
                    child: Container(color: lateColor),
                  ),
                if (att.absent > 0)
                  Flexible(
                    flex: att.absent,
                    child: Container(color: absentColor),
                  ),
                if (safeTotal > (att.present + att.late + att.absent))
                  Flexible(
                    flex: safeTotal - (att.present + att.late + att.absent),
                    child: Container(
                      color: scheme.outlineVariant.withValues(alpha: 0.45),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '${att.present + att.absent + att.late} of $total marked · Attendance saved',
          style: AppTypography.tabular(
            Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ),
      ],
    );
  }
}

class _MetricCell extends StatelessWidget {
  const _MetricCell({
    required this.label,
    required this.value,
    required this.valueColor,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppTypography.tabular(
              Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: valueColor,
                  ),
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.tabular(
                Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
              ),
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return chip;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: chip,
    );
  }
}
