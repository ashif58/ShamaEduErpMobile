import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../domain/timetable_models.dart';
import 'subject_color_palette.dart';

/// Vertical full-day bell timeline showing scheduled classes, amber breaks,
/// dashed free periods, past-period dimming, and live countdown progress.
class TimetableDayTimeline extends StatelessWidget {
  const TimetableDayTimeline({
    super.key,
    required this.bundle,
    required this.dayOfWeek,
    required this.colorIndexMap,
    required this.now,
    required this.highlightSubjectId,
    required this.onTapEntry,
  });

  final TimetableBundle bundle;
  final int dayOfWeek;
  final Map<String, int> colorIndexMap;
  final DateTime now;
  final int? highlightSubjectId;
  final void Function(TimetableEntry entry, TimetablePeriod period) onTapEntry;

  @override
  Widget build(BuildContext context) {
    final rows = bundle.effectivePeriods;
    final isToday = now.weekday == dayOfWeek;

    if (rows.isEmpty) {
      return const ShamaEmptyState(
        icon: Icons.schedule_rounded,
        title: 'No periods configured',
        message:
            'Your school has not configured bell periods or classes yet for this day.',
      );
    }

    return Column(
      children: [
        for (final period in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: period.isBreak
                ? _BreakTimelineRow(
                    period: period,
                    isNow: isToday && period.isNowAt(now),
                  )
                : _buildTeachingRow(context, period, isToday),
          ),
      ],
    );
  }

  Widget _buildTeachingRow(
    BuildContext context,
    TimetablePeriod period,
    bool isToday,
  ) {
    final entry = bundle.entryFor(dayOfWeek, period.periodId);
    final isNow = isToday && period.isNowAt(now);
    final isPast = isToday && !isNow && period.isPastAt(now);

    if (entry == null) {
      return _FreePeriodRow(period: period, isNow: isNow, isPast: isPast);
    }

    final isDimmedByFilter =
        highlightSubjectId != null && entry.subjectId != highlightSubjectId;
    final isMatch =
        highlightSubjectId != null && entry.subjectId == highlightSubjectId;

    return _ScheduledTimelineCard(
      entry: entry,
      period: period,
      mode: bundle.mode,
      colorIndexMap: colorIndexMap,
      isNow: isNow,
      isPast: isPast,
      isMatch: isMatch,
      isDimmedByFilter: isDimmedByFilter,
      now: now,
      onTap: () => onTapEntry(entry, period),
    );
  }
}

class _BreakTimelineRow extends StatelessWidget {
  const _BreakTimelineRow({required this.period, required this.isNow});

  final TimetablePeriod period;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colors = SubjectColorPalette.breakTokens(brightness);
    final duration = period.durationMinutes;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(
          color: isNow ? AppColors.warning : colors.border,
          width: isNow ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.free_breakfast_rounded,
            size: 16,
            color: colors.subtitle,
          ),
          const SizedBox(width: 8),
          Text(
            period.displayLabel,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: colors.title,
            ),
          ),
          if (duration != null) ...[
            const SizedBox(width: 6),
            Text(
              '• $duration min',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.subtitle,
              ),
            ),
          ],
          const Spacer(),
          Text(
            period.timeRange,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.subtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _FreePeriodRow extends StatelessWidget {
  const _FreePeriodRow({
    required this.period,
    required this.isNow,
    required this.isPast,
  });

  final TimetablePeriod period;
  final bool isNow;
  final bool isPast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Opacity(
      opacity: isPast ? 0.55 : 1.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: isNow
                ? AppColors.success
                : scheme.outlineVariant.withValues(alpha: 0.75),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Text(
                period.compactLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: Text(
                isNow ? 'Free Period • Now' : 'Free Period',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              period.timeRange,
              style: TextStyle(
                fontSize: 11,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduledTimelineCard extends StatelessWidget {
  const _ScheduledTimelineCard({
    required this.entry,
    required this.period,
    required this.mode,
    required this.colorIndexMap,
    required this.isNow,
    required this.isPast,
    required this.isMatch,
    required this.isDimmedByFilter,
    required this.now,
    required this.onTap,
  });

  final TimetableEntry entry;
  final TimetablePeriod period;
  final TimetableViewMode mode;
  final Map<String, int> colorIndexMap;
  final bool isNow;
  final bool isPast;
  final bool isMatch;
  final bool isDimmedByFilter;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);
    final colors = SubjectColorPalette.forSubject(
      subjectId: entry.subjectId,
      subjectName: entry.subjectName,
      indexMap: colorIndexMap,
      brightness: scheme.brightness,
    );

    final secondary = entry.secondaryLabelFor(mode);
    final remaining = period.remainingMinutesAt(now);
    final progress = period.elapsedFractionAt(now);

    final opacity = isDimmedByFilter ? 0.32 : (isPast ? 0.68 : 1.0);
    final borderColor = isNow
        ? AppColors.success
        : (isMatch ? accent : colors.border);

    return Opacity(
      opacity: opacity,
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                color: borderColor,
                width: (isNow || isMatch) ? 1.8 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subject-tinted period pill
                    Container(
                      width: 58,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.background,
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          Text(
                            period.compactLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: colors.title,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Text(
                            period.startTime.isNotEmpty
                                ? period.startTime
                                : entry.startTime,
                            style: TextStyle(
                              fontSize: 9.8,
                              fontWeight: FontWeight.w600,
                              color: colors.subtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.background,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(
                                  entry.shortSubjectCode,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: colors.title,
                                  ),
                                ),
                              ),
                              if (entry.hasSpecialType) ...[
                                const SizedBox(width: 5),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: scheme.outlineVariant
                                        .withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: Text(
                                    entry.entryType.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                              const Spacer(),
                              if (isNow)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                  ),
                                  child: Text(
                                    'NOW • ${remaining}m left',
                                    style: const TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              else if (entry.isLocked)
                                const Icon(
                                  Icons.lock_rounded,
                                  size: 13,
                                  color: AppColors.warningText,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            entry.subjectName.isNotEmpty
                                ? entry.subjectName
                                : entry.shortSubjectCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 8,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (secondary.isNotEmpty)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      mode == TimetableViewMode.classView
                                          ? Icons.person_outline_rounded
                                          : Icons.groups_outlined,
                                      size: 13,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      secondary,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ],
                                ),
                              if (entry.roomLabel.isNotEmpty)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.meeting_room_outlined,
                                      size: 13,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      entry.roomLabel,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              if (period.timeRange.isNotEmpty)
                                Text(
                                  period.timeRange,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant
                                            .withValues(alpha: 0.8),
                                      ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (isNow) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: AppColors.success
                          .withValues(alpha: isDark ? 0.25 : 0.14),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
