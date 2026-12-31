import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/auth/permissions_provider.dart';
import '../../../../core/feature_flags/feature_flag_service.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/school/school_branding_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utilities/asset_url.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/parent_child.dart';
import '../../domain/portal_role.dart';

/// Shared module directory displayed inside the "More" tab.
class MoreHubItem {
  const MoreHubItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.featureFlag,
    this.onTapKey,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final String? featureFlag;
  final String? onTapKey;
}

class MoreHubScreen extends ConsumerWidget {
  const MoreHubScreen({
    super.key,
    required this.role,
    required this.onOpenProfile,
    required this.onOpenModule,
  });

  final PortalRole role;
  final VoidCallback onOpenProfile;
  final ValueChanged<String> onOpenModule;

  List<MoreHubItem> _itemsForRole(FeatureFlagsState flags) {
    bool isOn(String? key) =>
        key == null || flags.isEnabled(key, defaultValue: true);

    final all = <MoreHubItem>[
      if (role == PortalRole.admin) ...[
        const MoreHubItem(
          icon: Icons.how_to_reg_rounded,
          title: 'Admissions',
          subtitle: 'Inquiries, registrations & approvals',
          color: AppColors.infoText,
          onTapKey: 'admissions',
        ),
        const MoreHubItem(
          icon: Icons.family_restroom_rounded,
          title: 'Parents',
          subtitle: 'Guardian directory & linked wards',
          color: AppColors.purple,
          onTapKey: 'parents',
        ),
      ],
      if (role == PortalRole.admin) ...[
        const MoreHubItem(
          icon: Icons.menu_book_rounded,
          title: 'Academics',
          subtitle: 'Classes, sections & lesson plans',
          color: AppColors.successText,
          onTapKey: 'academics',
        ),
        const MoreHubItem(
          icon: Icons.schedule_rounded,
          title: 'Timetable',
          subtitle: 'Daily & weekly class schedules',
          color: AppColors.purple,
          onTapKey: 'timetable',
        ),
      ],
      if (role == PortalRole.teacher) ...[
        const MoreHubItem(
          icon: Icons.menu_book_rounded,
          title: 'Homework',
          subtitle: 'Assign, manage & check submissions',
          color: AppColors.infoText,
          onTapKey: 'homework',
        ),
        const MoreHubItem(
          icon: Icons.edit_note_rounded,
          title: 'Lesson Plans',
          subtitle: 'Daily teaching plans & topics',
          color: AppColors.purple,
          onTapKey: 'lesson_plan',
        ),
        const MoreHubItem(
          icon: Icons.beach_access_rounded,
          title: 'My Leave',
          subtitle: 'Balances, apply & track requests',
          color: AppColors.peachText,
          onTapKey: 'leaves',
        ),
        const MoreHubItem(
          icon: Icons.schedule_rounded,
          title: 'My Timetable',
          subtitle: 'Daily & weekly period schedule',
          color: AppColors.successText,
          onTapKey: 'timetable',
        ),
      ],
      if (role == PortalRole.parent) ...[
        const MoreHubItem(
          icon: Icons.menu_book_rounded,
          title: 'Homework',
          subtitle: 'Assignments, due dates & status',
          color: AppColors.infoText,
          onTapKey: 'parent_homework',
        ),
        const MoreHubItem(
          icon: Icons.schedule_rounded,
          title: 'Class Timetable',
          subtitle: 'Daily & weekly period schedule',
          color: AppColors.purple,
          onTapKey: 'parent_timetable',
        ),
        const MoreHubItem(
          icon: Icons.assignment_turned_in_rounded,
          title: 'Results & Report Cards',
          subtitle: 'Published exam marks & grades',
          color: AppColors.warningText,
          onTapKey: 'parent_results',
        ),
        const MoreHubItem(
          icon: Icons.beach_access_rounded,
          title: 'Leave Applications',
          subtitle: 'Apply & track child leave requests',
          color: AppColors.peachText,
          onTapKey: 'parent_leaves',
        ),
      ],
      if (role == PortalRole.student) ...[
        const MoreHubItem(
          icon: Icons.assignment_turned_in_rounded,
          title: 'Exams & Hall Tickets',
          subtitle: 'Admit cards & published results',
          color: AppColors.warningText,
          onTapKey: 'student_exams',
        ),
        const MoreHubItem(
          icon: Icons.campaign_rounded,
          title: 'School Notices',
          subtitle: 'Circulars & announcements',
          color: AppColors.dangerText,
          onTapKey: 'student_notices',
        ),
        const MoreHubItem(
          icon: Icons.beach_access_rounded,
          title: 'My Leaves',
          subtitle: 'Apply & track leave requests',
          color: AppColors.peachText,
          onTapKey: 'student_leaves',
        ),
        const MoreHubItem(
          icon: Icons.account_balance_wallet_rounded,
          title: 'Fee Status',
          subtitle: 'Dues & payment receipts',
          color: AppColors.successText,
          onTapKey: 'student_fees',
        ),
      ],
      if (isOn('ENABLE_EXAMS') &&
          (role == PortalRole.admin || role == PortalRole.teacher))
        const MoreHubItem(
          icon: Icons.assignment_turned_in_rounded,
          title: 'Examinations',
          subtitle: 'Schedules, marks & report cards',
          color: AppColors.warningText,
          onTapKey: 'exams',
        ),
      if (role == PortalRole.admin) ...[
        const MoreHubItem(
          icon: Icons.badge_rounded,
          title: 'Teachers & Staff',
          subtitle: 'Faculty directory, HR & leave',
          color: AppColors.successText,
          onTapKey: 'staff',
        ),
        const MoreHubItem(
          icon: Icons.directions_bus_rounded,
          title: 'Transport',
          subtitle: 'Routes, vehicles & pickups',
          color: AppColors.peachText,
          featureFlag: 'ENABLE_TRANSPORT',
          onTapKey: 'transport',
        ),
        const MoreHubItem(
          icon: Icons.local_library_rounded,
          title: 'Library',
          subtitle: 'Catalog, issues & returns',
          color: AppColors.infoText,
          featureFlag: 'ENABLE_LIBRARY',
          onTapKey: 'library',
        ),
      ],
      const MoreHubItem(
        icon: Icons.campaign_rounded,
        title: 'Communication',
        subtitle: 'Notices, circulars & alerts',
        color: AppColors.dangerText,
        onTapKey: 'communication',
      ),
      if (role == PortalRole.admin)
        const MoreHubItem(
          icon: Icons.analytics_rounded,
          title: 'Reports',
          subtitle: 'Fee, attendance & academic insights',
          color: AppColors.primary,
          onTapKey: 'reports',
        ),
      const MoreHubItem(
        icon: Icons.settings_rounded,
        title: 'Profile & Settings',
        subtitle: 'Theme, biometrics & sign out',
        color: AppColors.iceText,
        onTapKey: 'settings',
      ),
    ];

    return all.where((item) => isOn(item.featureFlag)).toList();
  }

  void _showYearSwitcher(BuildContext context, WidgetRef ref) {
    final state = ref.read(academicYearProvider);
    if (state.years.isEmpty) return;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                'Select Academic Year',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            const Divider(height: 1),
            for (final year in state.years)
              ListTile(
                leading: Icon(
                  year.academicYearId == state.selectedYear?.academicYearId
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: Theme.of(ctx).colorScheme.primary,
                ),
                title: Text(year.yearName),
                trailing: year.isCurrent
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successBg,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Text(
                          'ACTIVE',
                          style: TextStyle(
                            color: AppColors.successText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    : null,
                onTap: () {
                  ref.read(academicYearProvider.notifier).selectYear(year);
                  Navigator.of(ctx).pop();
                },
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  void _showRoleSwitcher(BuildContext context, WidgetRef ref) {
    final perms = ref.read(permissionsProvider);
    if (perms.roles.length <= 1) return;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Text(
                'Switch Active Role',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            const Divider(height: 1),
            for (final r in perms.roles)
              ListTile(
                leading: Icon(
                  r.roleId == perms.activeRole?.roleId
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: Theme.of(ctx).colorScheme.primary,
                ),
                title: Text(r.roleName.isNotEmpty ? r.roleName : r.roleCode),
                subtitle: Text(resolvePortalRoleFromRole(r).displayName),
                onTap: () {
                  ref.read(permissionsProvider.notifier).selectRole(r);
                  if (resolvePortalRoleFromRole(r) == PortalRole.parent) {
                    ref.read(parentChildrenProvider.notifier).load();
                  }
                  Navigator.of(ctx).pop();
                },
              ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(featureFlagsProvider);
    final yearState = ref.watch(academicYearProvider);
    final permsState = ref.watch(permissionsProvider);
    final branding = ref.watch(schoolBrandingProvider);
    final session = ref.watch(authControllerProvider).session;
    final themeState = ref.watch(themeControllerProvider);
    final apiBaseUrl = ref.watch(dioProvider).options.baseUrl;
    final items = _itemsForRole(flags);
    final scheme = Theme.of(context).colorScheme;
    final primaryAccent = AppColors.readableAccent(
      scheme.primary,
      scheme.brightness,
    );
    final fallbackSchoolName = session?.tenant.schoolName.trim() ?? 'Shama ERP';
    final schoolName = (branding.displayName?.trim().isNotEmpty == true)
        ? branding.displayName!.trim()
        : fallbackSchoolName;
    final schoolCode = session?.tenant.schoolCode.trim() ?? '';
    final schoolInitials = branding.initialsFor(schoolName);
    final logoUrl = branding.logoUrl ??
        resolveAssetUrl(themeState.tenantTheme.logoUrl, apiBaseUrl) ??
        resolveAssetUrl(session?.tenant.theme.logoUrl, apiBaseUrl) ??
        '';
    final address = branding.formattedAddress;
    final activeRoleName =
        (permsState.activeRole?.roleName.trim().isNotEmpty == true)
            ? permsState.activeRole!.roleName.trim()
            : role.displayName;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.bottomBarClearance + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        // School profile & quick context card (campus/role/session switchers)
        Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.lg),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              InkWell(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.card),
                ),
                onTap: onOpenProfile,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md + 2),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: primaryAccent.withValues(alpha: 0.16),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: logoUrl.isNotEmpty
                            ? Image.network(
                                logoUrl,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Center(
                                  child: Text(
                                    schoolInitials,
                                    style: TextStyle(
                                      color: primaryAccent,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  schoolInitials,
                                  style: TextStyle(
                                    color: primaryAccent,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              schoolName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              address.isNotEmpty
                                  ? address
                                  : (schoolCode.isNotEmpty
                                      ? 'Campus: $schoolCode • $activeRoleName'
                                      : activeRoleName),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              if (yearState.selectedYear != null) ...[
                const Divider(height: 1),
                InkWell(
                  onTap: yearState.years.length > 1
                      ? () => _showYearSwitcher(context, ref)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md + 2,
                      vertical: AppSpacing.sm + 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.school_rounded,
                          size: 18,
                          color: primaryAccent,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Academic Year: ${yearState.selectedYear!.yearName}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        if (yearState.selectedYear!.isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successBg,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: const Text(
                              'ACTIVE',
                              style: TextStyle(
                                color: AppColors.successText,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        if (yearState.years.length > 1) ...[
                          const SizedBox(width: 4),
                          Icon(
                            Icons.expand_more_rounded,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              if (permsState.roles.length > 1) ...[
                const Divider(height: 1),
                InkWell(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.card),
                  ),
                  onTap: () => _showRoleSwitcher(context, ref),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md + 2,
                      vertical: AppSpacing.sm + 4,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 18,
                          color: primaryAccent,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Active Role: $activeRoleName',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        Text(
                          'Switch',
                          style: TextStyle(
                            color: primaryAccent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: primaryAccent,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Text(
          'All Modules',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.md,
            childAspectRatio: 1.42,
          ),
          itemBuilder: (context, index) {
            final item = items[index];
            return Material(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.card),
                onTap: () {
                  if (item.onTapKey == 'settings') {
                    onOpenProfile();
                  } else if (item.onTapKey != null) {
                    onOpenModule(item.onTapKey!);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.13),
                          borderRadius:
                              BorderRadius.circular(AppRadius.control),
                        ),
                        child: Icon(item.icon, size: 20, color: item.color),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            item.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
