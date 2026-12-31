import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/timetable_models.dart';
import 'subject_color_palette.dart';

/// Clean modal bottom sheet shown when a user taps any slot in Week Grid or Day
/// timeline view.
Future<void> showTimetablePeriodSheet(
  BuildContext context, {
  required TimetableEntry entry,
  required TimetablePeriod period,
  required TimetableViewMode mode,
  required Map<String, int> colorIndexMap,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final colors = SubjectColorPalette.forSubject(
        subjectId: entry.subjectId,
        subjectName: entry.subjectName,
        indexMap: colorIndexMap,
        brightness: scheme.brightness,
      );
      final duration = period.durationMinutes;

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      entry.shortSubjectCode,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colors.title,
                      ),
                    ),
                  ),
                  if (entry.hasSpecialType) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.outlineVariant.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.entryType.toUpperCase(),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  if (entry.isLocked) ...[
                    const Spacer(),
                    const Icon(
                      Icons.lock_rounded,
                      size: 16,
                      color: AppColors.warningText,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Locked',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warningText,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(
                entry.subjectName.isNotEmpty
                    ? entry.subjectName
                    : entry.shortSubjectCode,
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 16),
              _DetailRow(
                icon: Icons.calendar_today_rounded,
                label: 'Day & Period',
                value:
                    '${_dayName(entry.dayOfWeek)} • ${period.displayLabel}',
              ),
              _DetailRow(
                icon: Icons.schedule_rounded,
                label: 'Time',
                value: [
                  if (period.timeRange.isNotEmpty) period.timeRange,
                  if (duration != null) '$duration min',
                ].join(' • '),
              ),
              if (entry.classLabel.isNotEmpty)
                _DetailRow(
                  icon: Icons.groups_rounded,
                  label: 'Class & Section',
                  value: entry.classLabel,
                ),
              if (entry.teacherName.trim().isNotEmpty &&
                  mode == TimetableViewMode.classView)
                _DetailRow(
                  icon: Icons.person_rounded,
                  label: 'Teacher',
                  value: entry.teacherName.trim(),
                ),
              if (entry.roomLabel.isNotEmpty)
                _DetailRow(
                  icon: Icons.meeting_room_rounded,
                  label: 'Room',
                  value: entry.roomName?.trim().isNotEmpty == true &&
                          entry.roomCode?.trim().isNotEmpty == true &&
                          entry.roomName!.trim() != entry.roomCode!.trim()
                      ? '${entry.roomName!.trim()} (${entry.roomCode!.trim()})'
                      : entry.roomLabel,
                ),
              if (entry.notes != null && entry.notes!.isNotEmpty)
                _DetailRow(
                  icon: Icons.notes_rounded,
                  label: 'Notes',
                  value: entry.notes!,
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (value.trim().isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: scheme.outlineVariant.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _dayName(int dayOfWeek) => switch (dayOfWeek) {
      1 => 'Monday',
      2 => 'Tuesday',
      3 => 'Wednesday',
      4 => 'Thursday',
      5 => 'Friday',
      6 => 'Saturday',
      7 => 'Sunday',
      _ => 'Day $dayOfWeek',
    };
