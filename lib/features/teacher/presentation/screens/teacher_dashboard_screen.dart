import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../attendance/domain/attendance_models.dart';
import '../../../attendance/presentation/screens/class_roll_call_screen.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../shell/domain/portal_role.dart';
import '../../../shell/presentation/widgets/role_switcher_sheet.dart';
import '../../../notices/data/notice_repository.dart';
import '../../../notices/domain/notice_models.dart';
import '../../../timetable/data/timetable_repository.dart';
import '../../../timetable/domain/timetable_models.dart';
import '../../domain/teacher_models.dart';
import '../controllers/teacher_controller.dart';
import '../widgets/teacher_class_status_card.dart';
import '../widgets/teacher_live_period_banner.dart';

class TeacherDashboardScreen extends ConsumerWidget {
  const TeacherDashboardScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenModule,
  });

  final ValueChanged<String> onNavigateTab;
  final ValueChanged<String> onOpenModule;

  Future<void> _onRefresh(WidgetRef ref) async {
    await ref.read(academicYearProvider.notifier).load();
    ref.invalidate(teacherScopeProvider);
    ref.invalidate(classTeacherDashboardProvider);
    ref.invalidate(myTimetableProvider);
    ref.invalidate(noticesProvider);
    await Future.wait([
      ref.read(teacherScopeProvider.future).catchError((_) => null),
      ref
          .read(myTimetableProvider.future)
          .catchError((_) => const <TimetableEntry>[]),
      ref.read(noticesProvider.future).catchError((_) => const <NoticeItem>[]),
    ]);
  }

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _firstName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Teacher';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  void _openDirectRollCall(
    BuildContext context,
    WidgetRef ref,
    TeacherScope? scope,
  ) {
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    if (scope == null ||
        !scope.isClassTeacher ||
        yearId == null ||
        yearId <= 0) {
      onNavigateTab('Attendance');
      return;
    }

    final classId = scope.classTeacherOfClassId;
    TeacherClassSection? match;
    for (final s in scope.authorizedClassSections) {
      if (s.isClassTeacher) {
        match = s;
        break;
      }
    }

    final targetClassId = match?.classId ?? classId ?? 0;
    if (targetClassId <= 0) {
      onNavigateTab('Attendance');
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClassRollCallScreen(
          classStatus: ClassRollCallStatus(
            classId: targetClassId,
            className:
                match?.className ?? scope.classTeacherClassName ?? 'Class',
            sectionId: match?.sectionId ?? scope.classTeacherOfSectionId ?? 0,
            sectionName:
                match?.sectionName ?? scope.classTeacherSectionName ?? '',
          ),
          academicYearId: yearId,
          date: DateTime.now(),
          onSaved: () => ref.invalidate(classTeacherDashboardProvider),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullName = ref.watch(
      authControllerProvider.select((s) => s.session?.fullName ?? ''),
    );
    final selectedYear = ref.watch(
      academicYearProvider.select((s) => s.selectedYear),
    );
    final scopeAsync = ref.watch(teacherScopeProvider);
    final dashAsync = ref.watch(classTeacherDashboardProvider);
    final timetableAsync = ref.watch(myTimetableProvider);
    final noticesAsync = ref.watch(noticesProvider);
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    final now = DateTime.now();
    final todayDow = now.weekday; // 1 = Mon .. 7 = Sun

    final todayEntries = timetableAsync.maybeWhen(
      data: (entries) => entries.where((e) => e.dayOfWeek == todayDow).toList()
        ..sort((a, b) => a.periodNo.compareTo(b.periodNo)),
      orElse: () => const <TimetableEntry>[],
    );
    final currentScope = scopeAsync.maybeWhen(
      data: (scope) => scope,
      orElse: () => null,
    );
    final isClassTeacher = currentScope?.isClassTeacher ?? false;
    final isAttendanceMarked = dashAsync.maybeWhen(
      data: (data) => data?.attendanceToday.isMarked ?? false,
      orElse: () => false,
    );

    return RefreshIndicator(
      color: accent,
      onRefresh: () => _onRefresh(ref),
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          // 1. Compact Greeting + Academic Year Strip
          _CompactGreetingHeader(
            greeting: _greetingForHour(now.hour),
            firstName: _firstName(fullName),
            subtitle: scopeAsync.maybeWhen(
              data: (scope) {
                if (scope == null) return null;
                if (scope.isClassTeacher &&
                    scope.classTeacherLabel.isNotEmpty) {
                  return 'Class Teacher · ${scope.classTeacherLabel}';
                }
                final count = scope.authorizedClassSections.length;
                return '$count assigned class${count == 1 ? '' : 'es'}';
              },
              orElse: () => null,
            ),
            yearName: selectedYear?.yearName,
            isCurrentYear: selectedYear?.isCurrent ?? false,
          ),
          const SizedBox(height: AppSpacing.md),

          // 2. Live / Next Period Hero Banner (above the fold)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            child: timetableAsync.when(
              loading: () => const ShamaLoadingList(
                key: ValueKey('tt-loading'),
                itemCount: 1,
                itemHeight: 82,
              ),
              error: (err, _) => ShamaErrorState(
                key: const ValueKey('tt-error'),
                title: 'Could not load timetable',
                message: err.toString(),
                onRetry: () => ref.invalidate(myTimetableProvider),
              ),
              data: (_) => TeacherLivePeriodBanner(
                key: const ValueKey('tt-data'),
                todayEntries: todayEntries,
                isClassTeacher: isClassTeacher,
                isAttendanceMarked: isAttendanceMarked,
                onOpenAttendance: () =>
                    _openDirectRollCall(context, ref, currentScope),
                onOpenTimetable: () => onNavigateTab('Timetable'),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 3. Deduplicated Quick Actions (excludes Attendance/Timetable/Classes
          //    from bottom nav and Notices from top header bell)
          ShamaQuickActionGrid(
            crossAxisCount: 4,
            mainAxisExtent: 78,
            spacing: AppSpacing.sm,
            compact: false,
            items: [
              ShamaQuickActionItem(
                label: 'Homework',
                icon: Icons.menu_book_rounded,
                accentColor: AppColors.info,
                onTap: () => onOpenModule('homework'),
              ),
              ShamaQuickActionItem(
                label: 'Lessons',
                icon: Icons.edit_note_rounded,
                accentColor: AppColors.purple,
                onTap: () => onOpenModule('lesson_plan'),
              ),
              ShamaQuickActionItem(
                label: 'Marks',
                icon: Icons.assignment_turned_in_rounded,
                accentColor: AppColors.warning,
                onTap: () => onOpenModule('exams'),
              ),
              ShamaQuickActionItem(
                label: 'Leaves',
                icon: Icons.beach_access_rounded,
                accentColor: AppColors.peachText,
                onTap: () => onOpenModule('leaves'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // 4. Class Teacher Status Card (or Assigned Classes chips for subject teachers)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            child: scopeAsync.when(
              loading: () => const ShamaLoadingList(
                key: ValueKey('scope-loading'),
                itemCount: 1,
                itemHeight: 112,
              ),
              error: (err, _) => ShamaErrorState(
                key: const ValueKey('scope-error'),
                title: 'Could not load teacher profile',
                message: err.toString(),
                onRetry: () => ref.invalidate(teacherScopeProvider),
              ),
              data: (scope) {
                if (scope == null) {
                  return const ShamaEmptyState(
                    key: ValueKey('scope-empty'),
                    icon: Icons.person_off_outlined,
                    title: 'No teacher profile linked',
                    message:
                        'Ask your school administrator to link your login account to a teacher profile.',
                  );
                }
                if (!scope.isClassTeacher) {
                  return _AssignedClassesStrip(
                    key: const ValueKey('scope-subject'),
                    sections: scope.authorizedClassSections,
                    onViewClasses: () => onNavigateTab('Classes'),
                  );
                }
                return dashAsync.when(
                  loading: () => const ShamaLoadingList(
                    key: ValueKey('dash-loading'),
                    itemCount: 1,
                    itemHeight: 112,
                  ),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (data) => TeacherClassStatusCard(
                    key: const ValueKey('dash-data'),
                    className: scope.classTeacherLabel,
                    data: data ?? const ClassTeacherDashboardData(),
                    onMarkAttendance: () =>
                        _openDirectRollCall(context, ref, scope),
                    onOpenExams: () => onOpenModule('exams'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 5. Today's schedule (compact list)
          if (todayEntries.isNotEmpty) ...[
            ShamaSectionHeader(
              title: "Today's schedule",
              actionLabel: 'Full week',
              onAction: () => onNavigateTab('Timetable'),
            ),
            const SizedBox(height: AppSpacing.xs + 2),
            _TodayScheduleList(
              entries: todayEntries,
              nowMinutes: now.hour * 60 + now.minute,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // 6. Recent notices (compact rows)
          ShamaSectionHeader(
            title: 'Recent notices',
            actionLabel: 'View all',
            onAction: () => onOpenModule('notices'),
          ),
          const SizedBox(height: AppSpacing.xs + 2),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOut,
            child: noticesAsync.when(
              loading: () => const ShamaLoadingList(
                key: ValueKey('notices-loading'),
                itemCount: 1,
                itemHeight: 68,
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (notices) {
                if (notices.isEmpty) {
                  return const ShamaEmptyState(
                    key: ValueKey('notices-empty'),
                    icon: Icons.campaign_outlined,
                    title: 'No notices published yet',
                    message:
                        'School circulars and announcements will appear here once published.',
                  );
                }
                return ShamaCard(
                  key: const ValueKey('notices-data'),
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Column(
                    children: [
                      for (var i = 0; i < notices.take(3).length; i++) ...[
                        if (i > 0)
                          Divider(
                            height: 1,
                            indent: AppSpacing.md + 2,
                            endIndent: AppSpacing.md + 2,
                            color: scheme.outlineVariant,
                          ),
                        _CompactNoticeRow(
                          notice: notices[i],
                          onTap: () => onOpenModule('notices'),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactGreetingHeader extends StatelessWidget {
  const _CompactGreetingHeader({
    required this.greeting,
    required this.firstName,
    this.subtitle,
    this.yearName,
    this.isCurrentYear = false,
  });

  final String greeting;
  final String firstName;
  final String? subtitle;
  final String? yearName;
  final bool isCurrentYear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = context.brand;

    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final hasYear = yearName != null && yearName!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row 1: Identity (full width, never crowded by metadata pill) + Role Switch
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                '$greeting, $firstName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const RoleSwitchPill(
              currentRole: PortalRole.teacher,
              size: 34,
              padding: EdgeInsets.only(left: AppSpacing.sm),
            ),
          ],
        ),
        // Row 2: Role context subtitle + Academic Year pill
        if (hasSubtitle || hasYear) ...[
          const SizedBox(height: 5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (hasSubtitle)
                Expanded(
                  child: Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                )
              else
                const Spacer(),
              if (hasYear) ...[
                if (hasSubtitle) const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: brand.brandSoftBg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isCurrentYear) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Text(
                        yearName!,
                        style: AppTypography.tabular(
                          Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: brand.brandAccent,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _AssignedClassesStrip extends StatelessWidget {
  const _AssignedClassesStrip({
    super.key,
    required this.sections,
    required this.onViewClasses,
  });

  final List<TeacherClassSection> sections;
  final VoidCallback onViewClasses;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = context.brand;

    if (sections.isEmpty) {
      return const ShamaEmptyState(
        icon: Icons.groups_outlined,
        title: 'No classes assigned yet',
        message:
            'Your assigned classes and subjects will appear here once configured by the school admin.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShamaSectionHeader(
          title: 'My assigned classes',
          actionLabel: 'View all',
          onAction: onViewClasses,
        ),
        const SizedBox(height: AppSpacing.xs + 2),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs + 2,
          children: [
            for (final section in sections.take(8))
              InkWell(
                onTap: onViewClasses,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.class_outlined,
                        size: 14,
                        color: brand.brandAccent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        section.displayLabel,
                        style:
                            Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TodayScheduleList extends StatelessWidget {
  const _TodayScheduleList({
    required this.entries,
    required this.nowMinutes,
  });

  final List<TimetableEntry> entries;
  final int nowMinutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final visible = entries.take(5).toList();

    return ShamaCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        children: [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 68,
                endIndent: AppSpacing.md,
                color: scheme.outlineVariant,
              ),
            _TodayPeriodRow(
              entry: visible[i],
              nowMinutes: nowMinutes,
            ),
          ],
        ],
      ),
    );
  }
}

class _TodayPeriodRow extends StatelessWidget {
  const _TodayPeriodRow({
    required this.entry,
    required this.nowMinutes,
  });

  final TimetableEntry entry;
  final int nowMinutes;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = context.brand;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final start = parseTimeToMinutes(entry.startTime);
    final end = parseTimeToMinutes(entry.endTime);
    final isLive =
        start != null && end != null && nowMinutes >= start && nowMinutes < end;
    final isPast = end != null && nowMinutes >= end;

    final title = entry.isBreak
        ? (entry.periodLabel.isNotEmpty ? entry.periodLabel : 'Break')
        : (entry.subjectName.isNotEmpty ? entry.subjectName : 'Class Period');

    final details = [
      if (entry.classLabel.isNotEmpty) entry.classLabel,
      if (entry.roomLabel.isNotEmpty) 'Rm ${entry.roomLabel}',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: entry.isBreak
                  ? (isDark ? const Color(0xFF282012) : AppColors.warningBg)
                  : (isLive
                      ? brand.brandStrong
                      : (isPast
                          ? scheme.outlineVariant.withValues(alpha: 0.35)
                          : brand.brandSoftBg)),
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Column(
              children: [
                Text(
                  'P${entry.periodNo}',
                  style: AppTypography.tabular(
                    Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: entry.isBreak
                              ? (isDark
                                  ? const Color(0xFFFBBF24)
                                  : AppColors.warningText)
                              : (isLive
                                  ? Colors.white
                                  : (isPast
                                      ? scheme.onSurfaceVariant
                                      : brand.brandAccent)),
                        ),
                  ),
                ),
                if (entry.startTime.isNotEmpty)
                  Text(
                    entry.startTime,
                    style: AppTypography.tabular(
                      Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: isLive && !entry.isBreak
                                ? Colors.white.withValues(alpha: 0.88)
                                : scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isPast
                                  ? scheme.onSurfaceVariant
                                  : scheme.onSurface,
                            ),
                      ),
                    ),
                    if (isLive)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success
                              .withValues(alpha: isDark ? 0.22 : 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'Now',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? const Color(0xFF4ADE80)
                                        : AppColors.successText,
                                  ),
                        ),
                      )
                    else if (isPast)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.outlineVariant.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          'Done',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                        ),
                      ),
                  ],
                ),
                if (details.isNotEmpty || entry.endTime.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (details.isNotEmpty) details,
                      if (entry.startTime.isNotEmpty &&
                          entry.endTime.isNotEmpty)
                        '${entry.startTime}–${entry.endTime}',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.tabular(
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactNoticeRow extends StatelessWidget {
  const _CompactNoticeRow({
    required this.notice,
    required this.onTap,
  });

  final NoticeItem notice;
  final VoidCallback onTap;

  String _shortDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw.trim().split('T').first;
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateText = _shortDate(notice.publishedAt);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + 2,
          vertical: AppSpacing.sm + 2,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notice.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  if (notice.body.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      notice.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            if (dateText.isNotEmpty) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                dateText,
                style: AppTypography.tabular(
                  Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
