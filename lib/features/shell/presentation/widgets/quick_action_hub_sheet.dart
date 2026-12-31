import 'package:flutter/material.dart';

import '../../../../core/feature_flags/feature_flag_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/portal_role.dart';

class QuickHubAction {
  const QuickHubAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.targetTabLabel,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String? targetTabLabel;
}

List<QuickHubAction> buildQuickHubActions({
  required PortalRole role,
  required FeatureFlagsState flags,
}) {
  final attendanceOn = flags.isEnabled('ENABLE_ATTENDANCE', defaultValue: true);
  final feesOn = flags.isEnabled('ENABLE_FEES', defaultValue: true);

  return switch (role) {
    PortalRole.admin => [
        if (attendanceOn)
          const QuickHubAction(
            icon: Icons.fact_check_rounded,
            title: 'Take Attendance',
            subtitle: 'Mark daily roll call',
            color: AppColors.successText,
            targetTabLabel: 'Attendance',
          ),
        if (feesOn)
          const QuickHubAction(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Fee Summary',
            subtitle: 'Collections & dues',
            color: AppColors.infoText,
          ),
        const QuickHubAction(
          icon: Icons.campaign_rounded,
          title: 'School Notices',
          subtitle: 'View circulars',
          color: AppColors.warningText,
          targetTabLabel: 'Notices',
        ),
        const QuickHubAction(
          icon: Icons.calendar_month_rounded,
          title: 'Daily Schedule',
          subtitle: 'Classes & events',
          color: Color(0xFF7C3AED),
        ),
        const QuickHubAction(
          icon: Icons.person_search_rounded,
          title: 'Student Lookup',
          subtitle: 'Directory & profile',
          color: AppColors.secondary,
        ),
        const QuickHubAction(
          icon: Icons.event_note_rounded,
          title: 'Leave Approvals',
          subtitle: 'Pending requests',
          color: AppColors.dangerText,
        ),
      ],
    PortalRole.teacher => [
        if (attendanceOn)
          const QuickHubAction(
            icon: Icons.fact_check_rounded,
            title: 'Quick Attendance',
            subtitle: 'Mark class today',
            color: AppColors.successText,
            targetTabLabel: 'Attendance',
          ),
        const QuickHubAction(
          icon: Icons.menu_book_rounded,
          title: 'Post Homework',
          subtitle: 'Share class tasks',
          color: AppColors.infoText,
        ),
        const QuickHubAction(
          icon: Icons.calendar_month_rounded,
          title: 'My Schedule',
          subtitle: 'Today’s periods',
          color: Color(0xFF7C3AED),
        ),
        const QuickHubAction(
          icon: Icons.campaign_rounded,
          title: 'Notices',
          subtitle: 'Staff circulars',
          color: AppColors.warningText,
          targetTabLabel: 'Notices',
        ),
      ],
    PortalRole.parent => [
        if (feesOn)
          const QuickHubAction(
            icon: Icons.account_balance_wallet_rounded,
            title: 'Pay Fees',
            subtitle: 'Dues & receipts',
            color: AppColors.infoText,
            targetTabLabel: 'Fees',
          ),
        if (attendanceOn)
          const QuickHubAction(
            icon: Icons.event_available_rounded,
            title: 'Attendance',
            subtitle: 'Monthly summary',
            color: AppColors.successText,
          ),
        const QuickHubAction(
          icon: Icons.campaign_rounded,
          title: 'Notices',
          subtitle: 'School alerts',
          color: AppColors.warningText,
          targetTabLabel: 'Notices',
        ),
        const QuickHubAction(
          icon: Icons.event_busy_rounded,
          title: 'Apply Leave',
          subtitle: 'Child leave request',
          color: AppColors.dangerText,
        ),
      ],
    PortalRole.student => [
        const QuickHubAction(
          icon: Icons.schedule_rounded,
          title: 'Timetable',
          subtitle: 'Today’s classes',
          color: Color(0xFF7C3AED),
          targetTabLabel: 'Timetable',
        ),
        const QuickHubAction(
          icon: Icons.menu_book_rounded,
          title: 'Homework',
          subtitle: 'Tasks & submits',
          color: AppColors.infoText,
        ),
        const QuickHubAction(
          icon: Icons.campaign_rounded,
          title: 'Notices',
          subtitle: 'Announcements',
          color: AppColors.warningText,
          targetTabLabel: 'Notices',
        ),
        const QuickHubAction(
          icon: Icons.badge_outlined,
          title: 'Hall Ticket',
          subtitle: 'Exam passes',
          color: AppColors.successText,
        ),
      ],
  };
}

/// Executive 2-column Quick Action Hub bottom sheet mirroring the web
/// `bottom-nav.component.ts` raised center button experience.
Future<void> showQuickActionHubSheet({
  required BuildContext context,
  required PortalRole role,
  required FeatureFlagsState flags,
  required ValueChanged<String> onNavigateTab,
}) {
  final actions = buildQuickHubActions(role: role, flags: flags);

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      final scheme = Theme.of(sheetContext).colorScheme;
      final isDark = Theme.of(sheetContext).brightness == Brightness.dark;

      return Container(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
          border: Border(
            top: BorderSide(color: scheme.outlineVariant),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          MediaQuery.paddingOf(sheetContext).bottom + AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Action Hub',
                        style: Theme.of(sheetContext).textTheme.titleMedium,
                      ),
                      Text(
                        'Instant 1-tap school operations',
                        style: Theme.of(sheetContext)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  icon: const Icon(Icons.close_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.darkInput
                        : AppColors.lightBg,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: actions.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.95,
              ),
              itemBuilder: (context, index) {
                final action = actions[index];
                return Material(
                  color: isDark ? AppColors.darkInput : AppColors.lightBg,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadii.card),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      if (action.targetTabLabel != null) {
                        onNavigateTab(action.targetTabLabel!);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${action.title} will connect in the next phase.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadii.card),
                        border: Border.all(color: scheme.outlineVariant),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: action.color.withValues(alpha: 0.14),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.control),
                            ),
                            child: Icon(
                              action.icon,
                              size: 20,
                              color: action.color,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  action.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(fontSize: 13),
                                ),
                                Text(
                                  action.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      );
    },
  );
}
