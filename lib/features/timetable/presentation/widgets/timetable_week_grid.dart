import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/timetable_models.dart';
import 'subject_color_palette.dart';

/// Full 6-day × N-period visual timetable matrix mirroring the Web Master
/// Timetable with a sticky Period column, amber break rows, deterministic
/// 8-color subject cards, TODAY column highlight, and live NOW indicator.
class TimetableWeekGrid extends StatefulWidget {
  const TimetableWeekGrid({
    super.key,
    required this.bundle,
    required this.colorIndexMap,
    required this.now,
    required this.highlightSubjectId,
    required this.onTapEntry,
  });

  final TimetableBundle bundle;
  final Map<String, int> colorIndexMap;
  final DateTime now;
  final int? highlightSubjectId;
  final void Function(TimetableEntry entry, TimetablePeriod period) onTapEntry;

  @override
  State<TimetableWeekGrid> createState() => _TimetableWeekGridState();
}

class _TimetableWeekGridState extends State<TimetableWeekGrid> {
  static const double _periodColWidth = 68;
  static const double _minDayColWidth = 108;
  static const double _headerHeight = 46;
  static const double _cellHeight = 76;
  static const double _breakHeight = 44;

  static const _days = [
    (1, 'MON', 'Monday'),
    (2, 'TUE', 'Tuesday'),
    (3, 'WED', 'Wednesday'),
    (4, 'THU', 'Thursday'),
    (5, 'FRI', 'Friday'),
    (6, 'SAT', 'Saturday'),
  ];

  final ScrollController _horizontalController = ScrollController();
  bool _didAutoScroll = false;

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  void _autoScrollToToday(double dayColWidth, double viewportWidth) {
    if (_didAutoScroll) return;
    _didAutoScroll = true;
    final todayIdx = widget.now.weekday - 1;
    if (todayIdx < 0 || todayIdx >= _days.length) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_horizontalController.hasClients) return;
      final available = (viewportWidth - _periodColWidth).clamp(0.0, 2000.0);
      final target =
          (todayIdx * dayColWidth - (available - dayColWidth) / 2)
              .clamp(0.0, _horizontalController.position.maxScrollExtent);
      if (target > 0) {
        _horizontalController.animateTo(
          target,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);
    final rows = widget.bundle.effectivePeriods;
    final todayDow = widget.now.weekday;
    final breakColors = SubjectColorPalette.breakTokens(scheme.brightness);

    if (rows.isEmpty) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableForDays =
            (constraints.maxWidth - _periodColWidth - 2).clamp(0.0, 3000.0);
        final fitAllWidth = availableForDays / _days.length;
        final dayColWidth =
            fitAllWidth >= _minDayColWidth ? fitAllWidth : _minDayColWidth;
        final needsHScroll = dayColWidth * _days.length > availableForDays + 1;

        if (needsHScroll) {
          _autoScrollToToday(dayColWidth, constraints.maxWidth);
        }

        final totalDaysWidth = dayColWidth * _days.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (needsHScroll)
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
                child: Row(
                  children: [
                    Icon(
                      Icons.swipe_rounded,
                      size: 13,
                      color: accent,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Swipe sideways to view all days',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Period pinned',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Container(
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: isDark
                      ? scheme.outlineVariant.withValues(alpha: 0.85)
                      : scheme.outlineVariant,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sticky Period Column
                  SizedBox(
                    width: _periodColWidth,
                    child: Column(
                      children: [
                        Container(
                          height: _headerHeight,
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkInput
                                : const Color(0xFFF1F5F9),
                            border: Border(
                              right: BorderSide(color: scheme.outlineVariant),
                              bottom: BorderSide(color: scheme.outlineVariant),
                            ),
                          ),
                          child: Text(
                            'PERIOD',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        for (var r = 0; r < rows.length; r++)
                          _PeriodHeaderCell(
                            period: rows[r],
                            height: rows[r].isBreak
                                ? _breakHeight
                                : _cellHeight,
                            isNow: rows[r].isNowAt(widget.now) &&
                                todayDow <= 6,
                            isLast: r == rows.length - 1,
                            breakColors: breakColors,
                            accent: accent,
                          ),
                      ],
                    ),
                  ),

                  // Scrollable Days Matrix
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _horizontalController,
                      scrollDirection: Axis.horizontal,
                      physics: const ClampingScrollPhysics(),
                      child: SizedBox(
                        width: totalDaysWidth,
                        child: Column(
                          children: [
                            // Day Header Row
                            SizedBox(
                              height: _headerHeight,
                              child: Row(
                                children: [
                                  for (var d = 0; d < _days.length; d++)
                                    _DayHeaderCell(
                                      width: dayColWidth,
                                      shortName: _days[d].$2,
                                      fullName: _days[d].$3,
                                      isToday: _days[d].$1 == todayDow,
                                      isLast: d == _days.length - 1,
                                      accent: accent,
                                      isDark: isDark,
                                    ),
                                ],
                              ),
                            ),
                            // Matrix Rows
                            for (var r = 0; r < rows.length; r++)
                              if (rows[r].isBreak)
                                Container(
                                  height: _breakHeight,
                                  width: totalDaysWidth,
                                  decoration: BoxDecoration(
                                    color: breakColors.background,
                                    border: Border(
                                      bottom: r == rows.length - 1
                                          ? BorderSide.none
                                          : BorderSide(
                                              color: scheme.outlineVariant,
                                            ),
                                    ),
                                  ),
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.free_breakfast_rounded,
                                        size: 13,
                                        color: breakColors.subtitle,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        rows[r].displayLabel.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 1.2,
                                          color: breakColors.title,
                                        ),
                                      ),
                                      if (rows[r].timeRange.isNotEmpty) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          rows[r].timeRange,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: breakColors.subtitle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                )
                              else
                                SizedBox(
                                  height: _cellHeight,
                                  child: Row(
                                    children: [
                                      for (var d = 0; d < _days.length; d++)
                                        _MatrixSlotCell(
                                          width: dayColWidth,
                                          isLastCol: d == _days.length - 1,
                                          isLastRow: r == rows.length - 1,
                                          isTodayCol: _days[d].$1 == todayDow,
                                          isLiveNow: _days[d].$1 == todayDow &&
                                              rows[r].isNowAt(widget.now),
                                          entry: widget.bundle.entryFor(
                                            _days[d].$1,
                                            rows[r].periodId,
                                          ),
                                          period: rows[r],
                                          mode: widget.bundle.mode,
                                          colorIndexMap: widget.colorIndexMap,
                                          highlightSubjectId:
                                              widget.highlightSubjectId,
                                          accent: accent,
                                          isDark: isDark,
                                          onTapEntry: widget.onTapEntry,
                                        ),
                                    ],
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PeriodHeaderCell extends StatelessWidget {
  const _PeriodHeaderCell({
    required this.period,
    required this.height,
    required this.isNow,
    required this.isLast,
    required this.breakColors,
    required this.accent,
  });

  final TimetablePeriod period;
  final double height;
  final bool isNow;
  final bool isLast;
  final SubjectColorTokens breakColors;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final bg = period.isBreak
        ? breakColors.background
        : (isNow
            ? accent.withValues(alpha: isDark ? 0.2 : 0.1)
            : (isDark ? AppColors.darkCard : const Color(0xFFF8FAFC)));

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: 7,
        vertical: period.isBreak ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          right: BorderSide(color: scheme.outlineVariant),
          bottom: isLast
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  period.compactLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: period.isBreak
                        ? breakColors.title
                        : (isNow ? accent : scheme.onSurface),
                  ),
                ),
              ),
              if (isNow && !period.isBreak)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.success,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          if (period.startTime.isNotEmpty) ...[
            const SizedBox(height: 1),
            Text(
              period.startTime,
              maxLines: 1,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: period.isBreak
                    ? breakColors.subtitle
                    : scheme.onSurfaceVariant,
              ),
            ),
          ],
          if (!period.isBreak && period.endTime.isNotEmpty)
            Text(
              period.endTime,
              maxLines: 1,
              style: TextStyle(
                fontSize: 9,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.75),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayHeaderCell extends StatelessWidget {
  const _DayHeaderCell({
    required this.width,
    required this.shortName,
    required this.fullName,
    required this.isToday,
    required this.isLast,
    required this.accent,
    required this.isDark,
  });

  final double width;
  final String shortName;
  final String fullName;
  final bool isToday;
  final bool isLast;
  final Color accent;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isToday
        ? accent.withValues(alpha: isDark ? 0.22 : 0.1)
        : (isDark ? AppColors.darkInput : const Color(0xFFF8FAFC));

    return Container(
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          right: isLast
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
          bottom: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                shortName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                  color: isToday ? accent : scheme.onSurface,
                ),
              ),
              if (isToday) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'TODAY',
                    style: TextStyle(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.onColorFor(accent),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ],
          ),
          Text(
            fullName,
            style: TextStyle(
              fontSize: 9.5,
              color: isToday
                  ? accent.withValues(alpha: 0.85)
                  : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MatrixSlotCell extends StatelessWidget {
  const _MatrixSlotCell({
    required this.width,
    required this.isLastCol,
    required this.isLastRow,
    required this.isTodayCol,
    required this.isLiveNow,
    required this.entry,
    required this.period,
    required this.mode,
    required this.colorIndexMap,
    required this.highlightSubjectId,
    required this.accent,
    required this.isDark,
    required this.onTapEntry,
  });

  final double width;
  final bool isLastCol;
  final bool isLastRow;
  final bool isTodayCol;
  final bool isLiveNow;
  final TimetableEntry? entry;
  final TimetablePeriod period;
  final TimetableViewMode mode;
  final Map<String, int> colorIndexMap;
  final int? highlightSubjectId;
  final Color accent;
  final bool isDark;
  final void Function(TimetableEntry entry, TimetablePeriod period) onTapEntry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final slot = entry;

    final isMatch = highlightSubjectId != null &&
        slot != null &&
        slot.subjectId == highlightSubjectId;
    final isDimmed = highlightSubjectId != null &&
        slot != null &&
        slot.subjectId != highlightSubjectId;

    return Container(
      width: width,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isTodayCol
            ? accent.withValues(alpha: isDark ? 0.08 : 0.035)
            : null,
        border: Border(
          right: isLastCol
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
          bottom: isLastRow
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
      ),
      child: slot == null
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: scheme.outlineVariant.withValues(alpha: 0.55),
                  style: BorderStyle.solid,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '—',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                ),
              ),
            )
          : _buildFilledCard(context, slot, isMatch, isDimmed),
    );
  }

  Widget _buildFilledCard(
    BuildContext context,
    TimetableEntry slot,
    bool isMatch,
    bool isDimmed,
  ) {
    final brightness = Theme.of(context).brightness;
    final colors = SubjectColorPalette.forSubject(
      subjectId: slot.subjectId,
      subjectName: slot.subjectName,
      indexMap: colorIndexMap,
      brightness: brightness,
    );

    final secondary = slot.compactSecondaryFor(mode);
    final borderColor = isLiveNow
        ? AppColors.success
        : (isMatch ? accent : colors.border);

    return Opacity(
      opacity: isDimmed ? 0.32 : 1.0,
      child: Material(
        color: colors.background,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => onTapEntry(slot, period),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: borderColor,
                width: (isLiveNow || isMatch) ? 1.8 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            slot.shortSubjectCode,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: colors.title,
                              height: 1.1,
                            ),
                          ),
                        ),
                        if (isLiveNow)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'NOW',
                              style: TextStyle(
                                fontSize: 7,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          )
                        else if (slot.isLocked)
                          Icon(
                            Icons.lock_rounded,
                            size: 10,
                            color: colors.subtitle,
                          )
                        else if (slot.hasSpecialType)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 3,
                              vertical: 0.5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(
                                alpha: isDark ? 0.14 : 0.72,
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              slot.entryType.length > 4
                                  ? slot.entryType.substring(0, 3)
                                  : slot.entryType,
                              style: TextStyle(
                                fontSize: 7.5,
                                fontWeight: FontWeight.w800,
                                color: colors.title,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (secondary.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        secondary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.8,
                          fontWeight: FontWeight.w600,
                          color: colors.subtitle,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ],
                ),
                if (slot.roomLabel.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        Icons.meeting_room_outlined,
                        size: 9.5,
                        color: colors.subtitle.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 2.5),
                      Expanded(
                        child: Text(
                          slot.roomLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: colors.subtitle.withValues(alpha: 0.88),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
