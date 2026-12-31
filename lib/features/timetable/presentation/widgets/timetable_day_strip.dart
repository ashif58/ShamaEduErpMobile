import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Fixed equal-width 6-day pill strip (Mon–Sat).
/// Eliminates the horizontal label clipping seen with Material ChoiceChip on
/// narrow mobile viewports while showing Today dot and period count badges.
class TimetableDayStrip extends StatelessWidget {
  const TimetableDayStrip({
    super.key,
    required this.selectedDay,
    required this.todayDayOfWeek,
    required this.countForDay,
    required this.onSelectDay,
  });

  final int selectedDay;
  final int todayDayOfWeek;
  final int Function(int dayOfWeek) countForDay;
  final ValueChanged<int> onSelectDay;

  static const _days = [
    (1, 'Mon'),
    (2, 'Tue'),
    (3, 'Wed'),
    (4, 'Thu'),
    (5, 'Fri'),
    (6, 'Sat'),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return Row(
      children: [
        for (var i = 0; i < _days.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _DayPill(
              label: _days[i].$2,
              count: countForDay(_days[i].$1),
              isSelected: selectedDay == _days[i].$1,
              isToday: todayDayOfWeek == _days[i].$1,
              accent: accent,
              isDark: isDark,
              onTap: () => onSelectDay(_days[i].$1),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.isToday,
    required this.accent,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final bool isToday;
  final Color accent;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isSelected
        ? accent
        : (isToday
            ? accent.withValues(alpha: isDark ? 0.16 : 0.08)
            : scheme.surface);
    final border = isSelected
        ? accent
        : (isToday
            ? accent.withValues(alpha: 0.45)
            : scheme.outlineVariant);
    final fg = isSelected
        ? AppColors.onColorFor(accent)
        : (isToday ? accent : scheme.onSurface);
    final subFg = isSelected
        ? AppColors.onColorFor(accent).withValues(alpha: 0.85)
        : scheme.onSurfaceVariant;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.control),
            border: Border.all(color: border, width: isSelected ? 1.4 : 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 2),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.onColorFor(accent)
                            : accent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                count > 0 ? '$count' : '–',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: subFg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
