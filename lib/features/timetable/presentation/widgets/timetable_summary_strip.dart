import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/timetable_models.dart';

/// Compact summary row mirroring the web timetable's top progress bar.
class TimetableSummaryStrip extends StatelessWidget {
  const TimetableSummaryStrip({
    super.key,
    required this.bundle,
    required this.selectedDay,
    required this.isWeekView,
    required this.now,
  });

  final TimetableBundle bundle;
  final int selectedDay;
  final bool isWeekView;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    final totalTeaching = bundle.teachingPeriods.length;
    final dayCount = bundle.entryCountForDay(selectedDay);
    final freeCount = bundle.freeCountForDay(selectedDay);
    final weekTotal = bundle.entries.where((e) => !e.isBreak).length;
    final fillPct = bundle.fillPercent;
    final currentPeriod = bundle.currentPeriodAt(now);

    final double progress = isWeekView
        ? (fillPct / 100.0).clamp(0.0, 1.0)
        : (totalTeaching > 0
            ? (dayCount / totalTeaching).clamp(0.0, 1.0)
            : 0.0);

    final badgeLabel =
        isWeekView ? '$fillPct% scheduled' : '$dayCount / $totalTeaching slots';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: isDark
              ? scheme.outlineVariant.withValues(alpha: 0.7)
              : scheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _MiniMetric(
                label: isWeekView ? 'Week' : 'Classes',
                value: isWeekView ? '$weekTotal' : '$dayCount',
                color: accent,
              ),
              const SizedBox(width: 12),
              _MiniMetric(
                label: 'Free',
                value: '$freeCount',
                color: scheme.onSurfaceVariant,
              ),
              if (currentPeriod != null && now.weekday <= 6) ...[
                const SizedBox(width: 12),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success
                          .withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'NOW: ${currentPeriod.compactLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? const Color(0xFF4ADE80)
                                  : AppColors.successText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  badgeLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: scheme.outlineVariant.withValues(alpha: 0.4),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
