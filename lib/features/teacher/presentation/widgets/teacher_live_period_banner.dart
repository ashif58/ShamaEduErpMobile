import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../timetable/domain/timetable_models.dart';

enum _PeriodState { live, upcoming, completed }

class _ResolvedPeriod {
  const _ResolvedPeriod({
    required this.entry,
    required this.state,
    this.minutesDelta,
  });

  final TimetableEntry entry;
  final _PeriodState state;
  final int? minutesDelta;
}

/// Parses common backend time formats ("09:40", "09:40:00", "9:40 AM")
/// into minutes since midnight. Returns null when unparseable.
int? parseTimeToMinutes(String raw) {
  final value = raw.trim().toUpperCase();
  if (value.isEmpty) return null;

  final isPm = value.endsWith('PM');
  final isAm = value.endsWith('AM');
  final cleaned = value.replaceAll(RegExp(r'\s*(AM|PM)$'), '').trim();
  final parts = cleaned.split(':');
  if (parts.length < 2) return null;

  var hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null || minute < 0 || minute > 59) {
    return null;
  }

  if (isPm && hour < 12) hour += 12;
  if (isAm && hour == 12) hour = 0;
  if (hour < 0 || hour > 23) return null;

  return hour * 60 + minute;
}

String _formatMinutesDelta(int minutes) {
  if (minutes < 1) return 'now';
  if (minutes < 60) return '${minutes}m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

/// Contextual "Up Next / Live Now" hero card powered strictly by real
/// [TimetableEntry] rows from the backend. Never shows fake periods.
class TeacherLivePeriodBanner extends StatelessWidget {
  const TeacherLivePeriodBanner({
    super.key,
    required this.todayEntries,
    required this.onOpenAttendance,
    required this.onOpenTimetable,
    this.isClassTeacher = false,
    this.isAttendanceMarked = false,
  });

  final List<TimetableEntry> todayEntries;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenTimetable;
  final bool isClassTeacher;
  final bool isAttendanceMarked;

  _ResolvedPeriod? _resolvePeriod(List<TimetableEntry> entries) {
    if (entries.isEmpty) return null;

    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;

    final sorted = [...entries]
      ..sort((a, b) => a.periodNo.compareTo(b.periodNo));

    _ResolvedPeriod? nextUpcoming;

    for (final entry in sorted) {
      final start = parseTimeToMinutes(entry.startTime);
      final end = parseTimeToMinutes(entry.endTime);

      if (start != null && end != null) {
        if (nowMinutes >= start && nowMinutes < end) {
          return _ResolvedPeriod(
            entry: entry,
            state: _PeriodState.live,
            minutesDelta: end - nowMinutes,
          );
        }
        if (nowMinutes < start && nextUpcoming == null) {
          nextUpcoming = _ResolvedPeriod(
            entry: entry,
            state: _PeriodState.upcoming,
            minutesDelta: start - nowMinutes,
          );
        }
      }
    }

    if (nextUpcoming != null) return nextUpcoming;

    // Fallback when all time-parsed periods have already ended today.
    final anyHasTimes = sorted.any(
      (e) =>
          parseTimeToMinutes(e.startTime) != null &&
          parseTimeToMinutes(e.endTime) != null,
    );
    if (!anyHasTimes) {
      return _ResolvedPeriod(entry: sorted.first, state: _PeriodState.upcoming);
    }

    return _ResolvedPeriod(entry: sorted.last, state: _PeriodState.completed);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = context.brand;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolved = _resolvePeriod(todayEntries);

    if (resolved == null) {
      return ShamaCard(
        onTap: onOpenTimetable,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + 2,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: brand.brandSoftBg,
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
              child: Icon(
                Icons.event_available_outlined,
                size: 20,
                color: brand.brandAccent,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No classes scheduled today',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tap to review your weekly timetable',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: scheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      );
    }

    if (resolved.state == _PeriodState.completed) {
      final teachingCount = todayEntries.where((e) => !e.isBreak).length;
      return ShamaCard(
        onTap: onOpenTimetable,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + 2,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.successBg.withValues(alpha: isDark ? 0.16 : 1),
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
              child: Icon(
                Icons.check_circle_outline_rounded,
                size: 20,
                color: isDark ? const Color(0xFF4ADE80) : AppColors.successText,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All classes completed',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$teachingCount period${teachingCount == 1 ? '' : 's'} today · View timetable',
                    style: AppTypography.tabular(
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: scheme.onSurfaceVariant,
              size: 20,
            ),
          ],
        ),
      );
    }

    final entry = resolved.entry;
    final isLive = resolved.state == _PeriodState.live;
    final isBreak = entry.isBreak;
    final showAttendanceCta = !isBreak &&
        entry.periodNo == 1 &&
        isClassTeacher &&
        !isAttendanceMarked;

    final badgeLabel = switch ((isLive, isBreak, resolved.minutesDelta)) {
      (true, true, final m?) => 'BREAK · ${_formatMinutesDelta(m)} left',
      (true, false, final m?) => 'NOW · ${_formatMinutesDelta(m)} left',
      (true, _, null) => 'NOW',
      (false, true, final m?) => 'BREAK IN ${_formatMinutesDelta(m)}',
      (false, false, final m?) => 'NEXT · in ${_formatMinutesDelta(m)}',
      (false, _, null) => 'NEXT',
    };

    final title = isBreak
        ? (entry.periodLabel.isNotEmpty ? entry.periodLabel : 'Break')
        : (entry.subjectName.isNotEmpty ? entry.subjectName : 'Class Period');

    final metaParts = [
      if (entry.classLabel.isNotEmpty) entry.classLabel,
      if (entry.roomLabel.isNotEmpty) 'Room ${entry.roomLabel}',
    ];

    final timeRange = (entry.startTime.isNotEmpty && entry.endTime.isNotEmpty)
        ? '${entry.startTime}–${entry.endTime}'
        : entry.startTime;

    final accentBg = isBreak
        ? (isDark ? const Color(0xFF2B2212) : AppColors.warningBg)
        : (isLive ? brand.brandStrong : scheme.surface);
    final fg = isBreak
        ? (isDark ? const Color(0xFFFBBF24) : AppColors.warningText)
        : (isLive ? Colors.white : scheme.onSurface);
    final subFg = isBreak
        ? fg.withValues(alpha: 0.85)
        : (isLive
            ? Colors.white.withValues(alpha: 0.82)
            : scheme.onSurfaceVariant);
    final borderColor = isBreak
        ? AppColors.warning.withValues(alpha: 0.30)
        : (isLive ? Colors.transparent : scheme.outlineVariant);

    return Material(
      color: accentBg,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: InkWell(
        onTap: showAttendanceCta ? onOpenAttendance : onOpenTimetable,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isLive && !isBreak
                          ? Colors.white.withValues(alpha: 0.18)
                          : (isBreak
                              ? AppColors.warning.withValues(alpha: 0.18)
                              : brand.brandSoftBg),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isLive && !isBreak
                                ? const Color(0xFF4ADE80)
                                : (isBreak
                                    ? AppColors.warning
                                    : brand.brandAccent),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'P${entry.periodNo} · $badgeLabel',
                          style: AppTypography.tabular(
                            Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.2,
                                  color: isLive && !isBreak
                                      ? Colors.white
                                      : (isBreak
                                          ? (isDark
                                              ? const Color(0xFFFBBF24)
                                              : AppColors.warningText)
                                          : brand.brandAccent),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (timeRange.isNotEmpty)
                    Text(
                      timeRange,
                      style: AppTypography.tabular(
                        Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: subFg,
                            ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm + 2),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: fg,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                        if (metaParts.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            metaParts.join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: subFg,
                                      fontWeight: FontWeight.w500,
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (showAttendanceCta) ...[
                    const SizedBox(width: AppSpacing.sm),
                    FilledButton(
                      onPressed: onOpenAttendance,
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            isLive ? Colors.white : brand.brandStrong,
                        foregroundColor:
                            isLive ? brand.brandStrong : Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                        ),
                        textStyle:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                      child: const Text('Mark Attendance'),
                    ),
                  ] else if (!isBreak) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: subFg,
                      size: 20,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
