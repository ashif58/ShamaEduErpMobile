import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/auth/permissions_provider.dart';
import '../../../../core/feature_flags/feature_flag_service.dart';
import '../../../../core/platform/platform_status_provider.dart';
import '../../../../core/school/school_branding_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utilities/currency_formatter.dart';
import '../../../../core/widgets/shama_button.dart';
import '../../../../core/widgets/shama_card.dart';
import '../../../../core/widgets/shama_error_state.dart';
import '../../../../core/widgets/shama_loading.dart';
import '../../../../core/widgets/shama_stat_card.dart';
import '../../../../core/widgets/shama_ui.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../shell/data/parent_child.dart';
import '../../../shell/domain/portal_role.dart';
import '../../../shell/presentation/widgets/child_switcher_sheet.dart';
import '../../../shell/presentation/widgets/role_switcher_sheet.dart';
import '../../domain/dashboard_models.dart';
import '../controllers/dashboard_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenActionHub,
  });

  final ValueChanged<String> onNavigateTab;
  final VoidCallback onOpenActionHub;

  Future<void> _onRefresh(WidgetRef ref, PortalRole role) async {
    final tasks = <Future<void>>[
      ref.read(themeControllerProvider.notifier).fetchTenantTheme(),
      ref.read(schoolBrandingProvider.notifier).refresh(),
      ref.read(permissionsProvider.notifier).refresh(),
      ref.read(featureFlagsProvider.notifier).load(),
      ref.read(platformStatusProvider.notifier).refresh(),
      ref.read(academicYearProvider.notifier).load(),
    ];
    final yearId = ref.read(academicYearProvider).selectedYear?.academicYearId;
    if (role == PortalRole.admin && yearId != null && yearId > 0) {
      tasks.add(
        ref.read(dashboardControllerProvider.notifier).loadForYear(yearId),
      );
    }
    if (role == PortalRole.parent) {
      tasks.add(ref.read(parentChildrenProvider.notifier).load());
    }
    await Future.wait(tasks);
  }

  void _showYearPicker(BuildContext context, WidgetRef ref) {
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
                    ? const ShamaStatusBadge(
                        label: 'ACTIVE',
                        variant: ShamaBadgeVariant.active,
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).session;
    final permsState = ref.watch(permissionsProvider);
    final role = permsState.resolveActivePortalRole(session?.roles ?? const []);
    final yearState = ref.watch(academicYearProvider);
    final dashState = ref.watch(dashboardControllerProvider);
    final childrenState = ref.watch(parentChildrenProvider);
    final scheme = Theme.of(context).colorScheme;
    final primaryAccent = AppColors.readableAccent(
      scheme.primary,
      scheme.brightness,
    );

    return RefreshIndicator(
      onRefresh: () => _onRefresh(ref, role),
      color: primaryAccent,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.bottomBarClearance + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          // Academic Year selector pill matching reference screenshot
          if (role != PortalRole.parent && yearState.selectedYear != null) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _AcademicYearPill(
                yearName: yearState.selectedYear!.yearName,
                isActive: yearState.selectedYear!.isCurrent,
                onTap: () => _showYearPicker(context, ref),
              ),
            ),
            const SizedBox(height: AppSpacing.md + 2),
          ],

          // Header row: Role switcher (or static shield) + Dashboard Title
          Row(
            children: [
              RoleSwitchPill(
                currentRole: role,
                fallbackIcon: Icons.shield_outlined,
                size: 36,
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Text(
                  switch (role) {
                    PortalRole.admin => switch (dashState.activeTab) {
                        DashboardRoleTab.admin => 'Admin Dashboard',
                        DashboardRoleTab.principal => 'Principal Dashboard',
                        DashboardRoleTab.accountant => 'Accountant Dashboard',
                      },
                    PortalRole.teacher => 'Teacher Dashboard',
                    PortalRole.parent => 'Parent Dashboard',
                    PortalRole.student => 'Student Dashboard',
                  },
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Role switcher segmented pills for Admin
          if (role == PortalRole.admin) ...[
            _RoleTabSwitcher(
              activeTab: dashState.activeTab,
              onSelect: (tab) => ref
                  .read(dashboardControllerProvider.notifier)
                  .selectTab(tab, yearState.selectedYear?.academicYearId),
            ),
            const SizedBox(height: AppSpacing.md + 2),
          ],

          // Parent active child card
          if (role == PortalRole.parent) ...[
            _ActiveChildHeaderRow(
              childCount: childrenState.children.length,
              onSwitch: childrenState.children.length > 1
                  ? () => showChildSwitcherSheet(context, ref)
                  : null,
            ),
            const SizedBox(height: AppSpacing.sm),
            _ParentChildCard(state: childrenState),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Quick Access Card (4 pastel icon tiles)
          _QuickAccessCard(
            role: role,
            onNavigateTab: onNavigateTab,
            onOpenActionHub: onOpenActionHub,
          ),
          const SizedBox(height: AppSpacing.md + 2),

          // Live API-driven metrics for Admin
          if (role == PortalRole.admin) ...[
            if (dashState.isLoading &&
                dashState.adminData == null &&
                dashState.principalData == null)
              const ShamaLoadingList(itemCount: 3, itemHeight: 112)
            else if (dashState.errorMessage != null)
              ShamaErrorState(
                title: 'Could not load metrics',
                message: dashState.errorMessage!,
                onRetry: () {
                  final id = yearState.selectedYear?.academicYearId;
                  if (id != null && id > 0) {
                    ref
                        .read(dashboardControllerProvider.notifier)
                        .loadForYear(id);
                  }
                },
              )
            else if (dashState.activeTab == DashboardRoleTab.principal &&
                dashState.principalData != null)
              _PrincipalMetricsSection(data: dashState.principalData!)
            else if (dashState.adminData != null)
              _AdminMetricsSection(
                data: dashState.adminData!,
                onCollectFees: () => onNavigateTab('Fees'),
                onOpenAttendance: () => onNavigateTab('Attendance'),
              )
            else
              const ShamaEmptyState(
                icon: Icons.calendar_today_outlined,
                title: 'No active academic year selected',
                message:
                    'Select an academic year above to load live dashboard metrics from the database.',
              ),
          ] else ...[
            const ShamaSectionHeader(title: 'Recent Notices'),
            const SizedBox(height: AppSpacing.sm),
            const ShamaEmptyState(
              icon: Icons.campaign_outlined,
              title: 'No notices published yet',
              message:
                  'School circulars and announcements will appear here once published.',
            ),
          ],
        ],
      ),
    );
  }
}

class _AcademicYearPill extends StatelessWidget {
  const _AcademicYearPill({
    required this.yearName,
    required this.isActive,
    required this.onTap,
  });

  final String yearName;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm - 1,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.home_outlined, size: 15, color: accent),
              const SizedBox(width: 6),
              Text(
                yearName,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: 12.5,
                    ),
              ),
              if (isActive) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: const Text(
                    'ACTIVE',
                    style: TextStyle(
                      color: AppColors.successText,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleTabSwitcher extends StatelessWidget {
  const _RoleTabSwitcher({
    required this.activeTab,
    required this.onSelect,
  });

  final DashboardRoleTab activeTab;
  final ValueChanged<DashboardRoleTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final brand = context.brand;
    final activeBg = brand.brandStrong;
    final activeFg = brand.onBrandStrong;

    const tabs = [
      (DashboardRoleTab.admin, 'Admin', Icons.shield_outlined),
      (
        DashboardRoleTab.principal,
        'Principal',
        Icons.workspace_premium_outlined
      ),
      (DashboardRoleTab.accountant, 'Accountant', Icons.receipt_long_outlined),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          for (final (tab, label, icon) in tabs)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: () => onSelect(tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: activeTab == tab ? activeBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    boxShadow: activeTab == tab
                        ? [
                            BoxShadow(
                              color: activeBg.withValues(alpha: 0.24),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 15,
                        color: activeTab == tab
                            ? activeFg
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: activeTab == tab
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: activeTab == tab
                                ? activeFg
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.role,
    required this.onNavigateTab,
    required this.onOpenActionHub,
  });

  final PortalRole role;
  final ValueChanged<String> onNavigateTab;
  final VoidCallback onOpenActionHub;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    final tiles = switch (role) {
      PortalRole.admin => [
          (
            'Quick\nAccess',
            Icons.bolt_rounded,
            AppColors.warningText,
            AppColors.warningBg,
            onOpenActionHub,
          ),
          (
            'Fee\nReports',
            Icons.bar_chart_rounded,
            AppColors.successText,
            AppColors.successBg,
            () => onNavigateTab('Fees'),
          ),
          (
            'Roll-Call\nStatus',
            Icons.fact_check_outlined,
            AppColors.dangerText,
            AppColors.dangerBg,
            () => onNavigateTab('Attendance'),
          ),
          (
            'Student\nDirectory',
            Icons.person_search_outlined,
            AppColors.infoText,
            AppColors.infoBg,
            () => onNavigateTab('Students'),
          ),
        ],
      _ => [
          (
            'Quick\nAccess',
            Icons.bolt_rounded,
            AppColors.warningText,
            AppColors.warningBg,
            onOpenActionHub,
          ),
          (
            'Attendance',
            Icons.fact_check_outlined,
            AppColors.successText,
            AppColors.successBg,
            () => onNavigateTab('Attendance'),
          ),
          (
            'Fees',
            Icons.account_balance_wallet_outlined,
            AppColors.dangerText,
            AppColors.dangerBg,
            () => onNavigateTab('Fees'),
          ),
          (
            'More',
            Icons.grid_view_rounded,
            AppColors.infoText,
            AppColors.infoBg,
            () => onNavigateTab('More'),
          ),
        ],
    };

    return ShamaCard(
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 17, color: accent),
              const SizedBox(width: 6),
              Text(
                'Quick Access',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    onTap: tiles[i].$5,
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                    ? tiles[i].$3.withValues(alpha: 0.18)
                                    : tiles[i].$4,
                            borderRadius:
                                BorderRadius.circular(AppRadius.control),
                          ),
                          child: Icon(
                            tiles[i].$2,
                            color: tiles[i].$3,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tiles[i].$1,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                    height: 1.2,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminMetricsSection extends StatelessWidget {
  const _AdminMetricsSection({
    required this.data,
    required this.onCollectFees,
    required this.onOpenAttendance,
  });

  final AdminDashboardModel data;
  final VoidCallback onCollectFees;
  final VoidCallback onOpenAttendance;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasOverdue = data.duesAging.totalPending > 0;
    final leaveClear = data.staffSummary.leavePendingCount == 0;

    return Column(
      children: [
        // 2x2 pastel KPI grid matching reference screenshot
        Row(
          children: [
            Expanded(
              child: ShamaStatCard(
                label: 'Active Staff',
                value: '${data.staffSummary.totalActiveStaff}',
                subtitle: 'Institutional staff on rolls',
                icon: Icons.groups_outlined,
                tone: ShamaStatTone.mint,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ShamaStatCard(
                label: 'Leave Pending',
                value: '${data.staffSummary.leavePendingCount}',
                pillLabel: leaveClear ? 'All Clear' : 'Action Needed',
                icon: Icons.calendar_today_outlined,
                tone: leaveClear ? ShamaStatTone.ice : ShamaStatTone.rose,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: ShamaStatCard(
                label: 'Monthly Messages',
                value: '${data.communicationVolumeThisMonth}',
                subtitle: 'Outbound notifications',
                icon: Icons.chat_bubble_outline_rounded,
                tone: ShamaStatTone.sky,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ShamaStatCard(
                label: 'Overdue Dues',
                value: formatInr(data.duesAging.totalPending),
                pillLabel: hasOverdue ? 'Aging Active' : 'No Dues',
                subtitle: 'Total pending dues',
                icon: Icons.currency_rupee_rounded,
                tone: ShamaStatTone.amber,
                onTap: onCollectFees,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md + 2),

        // Fee Collection Trend Card
        ShamaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.trending_up_rounded,
                      size: 18,
                      color: AppColors.successText,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Fee Collection Trend',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: onCollectFees,
                    icon: Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.secondary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      'Period Total: ${formatInr(data.totalVolume)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.readableAccent(
                              scheme.primary,
                              scheme.brightness,
                            ),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  ShamaButton(
                    label: 'Collect Fees',
                    icon: Icons.add_rounded,
                    variant: ShamaButtonVariant.accent,
                    isCompact: true,
                    onPressed: onCollectFees,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkInput
                      : AppColors.lightBg,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _TrendMiniColumn(
                        label: 'Total Volume',
                        value: formatInr(data.totalVolume),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 34,
                      color: scheme.outlineVariant,
                    ),
                    Expanded(
                      child: _TrendMiniColumn(
                        label: 'Daily Avg',
                        value: formatInr(data.dailyAverage),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 34,
                      color: scheme.outlineVariant,
                    ),
                    Expanded(
                      child: _TrendMiniColumn(
                        label: 'Peak Collection',
                        value: formatInr(data.peakCollection),
                        highlight: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md + 2),

        // Admission Funnel & Dues Aging Summary
        ShamaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Admissions Funnel',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _TrendMiniColumn(
                      label: 'Inquiries',
                      value: '${data.admissionFunnel.inquiries}',
                    ),
                  ),
                  Expanded(
                    child: _TrendMiniColumn(
                      label: 'Registrations',
                      value: '${data.admissionFunnel.registrations}',
                    ),
                  ),
                  Expanded(
                    child: _TrendMiniColumn(
                      label: 'Admissions',
                      value: '${data.admissionFunnel.admissions}',
                      highlight: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ShamaButton(
          label: 'Open Attendance Overview',
          icon: Icons.fact_check_outlined,
          trailingIcon: Icons.chevron_right_rounded,
          variant: ShamaButtonVariant.outlined,
          expand: true,
          onPressed: onOpenAttendance,
        ),
      ],
    );
  }
}

class _PrincipalMetricsSection extends StatelessWidget {
  const _PrincipalMetricsSection({required this.data});

  final PrincipalDashboardModel data;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ShamaStatCard(
                label: 'Student Attendance',
                value: '${data.studentAttendancePct.toStringAsFixed(1)}%',
                subtitle: 'Today',
                icon: Icons.school_outlined,
                tone: ShamaStatTone.mint,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ShamaStatCard(
                label: 'Staff Attendance',
                value: '${data.staffAttendancePct.toStringAsFixed(1)}%',
                subtitle: 'Today',
                icon: Icons.badge_outlined,
                tone: ShamaStatTone.sky,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: ShamaStatCard(
                label: 'Collected Today',
                value: formatInr(data.collectedToday),
                icon: Icons.currency_rupee_rounded,
                tone: ShamaStatTone.mint,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ShamaStatCard(
                label: 'Overdue Dues',
                value: formatInr(data.overdueDues),
                icon: Icons.warning_amber_rounded,
                tone: ShamaStatTone.amber,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: ShamaStatCard(
                label: 'Upcoming Exams',
                value: '${data.upcomingExams}',
                subtitle: '${data.publishedResults} published',
                icon: Icons.assignment_outlined,
                tone: ShamaStatTone.indigo,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: ShamaStatCard(
                label: 'Leave Pending',
                value: '${data.leavePendingCount}',
                pillLabel:
                    data.leavePendingCount == 0 ? 'All Clear' : 'Pending',
                icon: Icons.event_note_outlined,
                tone: ShamaStatTone.ice,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrendMiniColumn extends StatelessWidget {
  const _TrendMiniColumn({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: highlight ? AppColors.successText : scheme.onSurface,
                ),
          ),
        ],
      ),
    );
  }
}

class _ParentChildCard extends StatelessWidget {
  const _ParentChildCard({required this.state});

  final ParentChildrenState state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (state.isLoading && state.children.isEmpty) {
      return const ShamaLoadingIndicator();
    }

    final child = state.selectedChild;
    if (child == null) {
      return const ShamaEmptyState(
        icon: Icons.family_restroom_rounded,
        title: 'No linked students',
        message: 'No children are linked to this parent account yet.',
      );
    }

    final duesColor = switch (child.duesStatus) {
      'RED' => AppColors.dangerText,
      'AMBER' => AppColors.warningText,
      _ => AppColors.successText,
    };
    final attendanceAccent = AppColors.readableAccent(
      scheme.primary,
      scheme.brightness,
    );

    return ShamaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primary.withValues(alpha: 0.14),
                foregroundColor: attendanceAccent,
                child: Text(
                  child.fullName.isNotEmpty
                      ? child.fullName[0].toUpperCase()
                      : 'S',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.fullName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${child.classLabel}${child.rollNo.isNotEmpty ? ' • Roll ${child.rollNo}' : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              ShamaStatusBadge(
                label: child.duesStatus == 'RED'
                    ? 'Due'
                    : child.duesStatus == 'AMBER'
                        ? 'Partial'
                        : 'Clear',
                variant: switch (child.duesStatus) {
                  'RED' => ShamaBadgeVariant.danger,
                  'AMBER' => ShamaBadgeVariant.pending,
                  _ => ShamaBadgeVariant.active,
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: ShamaStatCard(
                  label: 'Attendance',
                  value: child.attendancePct != null
                      ? '${child.attendancePct!.toStringAsFixed(1)}%'
                      : '—',
                  icon: Icons.event_available_rounded,
                  tone: ShamaStatTone.mint,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: ShamaStatCard(
                  label: 'Fees Due',
                  value: formatInr(child.totalPendingDues),
                  icon: Icons.currency_rupee_rounded,
                  tone: ShamaStatTone.amber,
                  valueColor: duesColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActiveChildHeaderRow extends StatelessWidget {
  const _ActiveChildHeaderRow({
    required this.childCount,
    this.onSwitch,
  });

  final int childCount;
  final VoidCallback? onSwitch;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Text(
          'Active Child',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        if (childCount > 0) ...[
          const SizedBox(width: AppSpacing.xs + 2),
          Container(
            constraints: const BoxConstraints(minWidth: 22),
            height: 22,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: brand.brandSoftBg,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              '$childCount',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: brand.brandAccent,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
        const Spacer(),
        if (onSwitch != null)
          Tooltip(
            message: 'Switch child',
            child: Material(
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onSwitch,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    size: 17,
                    color: brand.brandAccent,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
