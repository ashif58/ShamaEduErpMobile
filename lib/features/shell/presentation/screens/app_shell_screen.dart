import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/auth/permissions_provider.dart';
import '../../../../core/feature_flags/feature_flag_service.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/platform/broadcast_banner.dart';
import '../../../../core/school/school_branding_provider.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utilities/asset_url.dart';
import '../../../../core/widgets/shama_app_bar.dart';
import '../../../../core/widgets/shama_curved_bottom_nav_bar.dart';
import '../../../../core/widgets/shama_curved_header.dart';
import '../../../attendance/presentation/screens/attendance_overview_screen.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../dashboard/presentation/screens/dashboard_screen.dart';
import '../../../exams/presentation/screens/teacher_exams_screen.dart';
import '../../../fees/presentation/screens/fees_overview_screen.dart';
import '../../../homework/presentation/screens/homework_screen.dart';
import '../../../leaves/presentation/screens/my_leave_screen.dart';
import '../../../lesson_plan/presentation/screens/lesson_plan_screen.dart';
import '../../../notices/data/notice_repository.dart';
import '../../../notices/presentation/screens/notices_screen.dart';
import '../../../parent/presentation/screens/parent_portal_screens.dart';
import '../../../student/presentation/screens/student_portal_screens.dart';
import '../../../students/presentation/screens/students_directory_screen.dart';
import '../../../teacher/presentation/screens/teacher_attendance_screen.dart';
import '../../../teacher/presentation/screens/teacher_classes_screen.dart';
import '../../../teacher/presentation/screens/teacher_dashboard_screen.dart';
import '../../../timetable/presentation/screens/my_timetable_screen.dart';
import '../../domain/portal_role.dart';
import '../widgets/quick_action_hub_sheet.dart';
import '../widgets/role_switcher_sheet.dart';
import 'module_placeholder_screen.dart';
import 'more_hub_screen.dart';
import 'profile_screen.dart';

class _ShellTab {
  const _ShellTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final WidgetBuilder builder;
}

class AppShellScreen extends ConsumerStatefulWidget {
  const AppShellScreen({super.key});

  @override
  ConsumerState<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends ConsumerState<AppShellScreen> {
  int _selectedIndex = 0;
  int? _lastActiveRoleId;
  String? _promptedRoleForToken;

  void _navigateToTabLabel(List<_ShellTab> tabs, String label) {
    final idx = tabs.indexWhere((t) => t.label == label);
    if (idx >= 0) {
      setState(() => _selectedIndex = idx);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label module will open from the More hub.')),
      );
    }
  }

  void _openProfileScreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => Scaffold(
          appBar: const ShamaAppBar(
            title: 'Profile & Settings',
            showBackButton: true,
          ),
          body: const ProfileScreen(),
        ),
      ),
    );
  }

  void _openModulePlaceholder(String key) {
    final liveScreen = switch (key) {
      'homework' => ('Homework', const HomeworkScreen()),
      'lesson_plan' => ('Lesson Plans', const LessonPlanScreen()),
      'exams' => ('Exams & Marks', const TeacherExamsScreen()),
      'leaves' => ('My Leave', const MyLeaveScreen()),
      'timetable' => ('My Timetable', const MyTimetableScreen()),
      'notices' || 'communication' => ('Notices', const NoticesScreen()),
      'parent_homework' => ('Homework', const ParentHomeworkScreen()),
      'parent_timetable' => ('Class Timetable', const ParentTimetableScreen()),
      'parent_results' => (
          'Results & Report Cards',
          const ParentResultsScreen()
        ),
      'parent_leaves' => ('Leave Applications', const ParentLeavesScreen()),
      'parent_notices' => ('School Notices', const ParentNoticesScreen()),
      'student_exams' => ('Exams & Hall Tickets', const StudentExamsScreen()),
      'student_notices' => ('School Notices', const StudentNoticesScreen()),
      'student_leaves' => ('My Leaves', const StudentLeavesScreen()),
      'student_fees' => ('Fee Status', const StudentFeesScreen()),
      _ => null,
    };

    if (liveScreen != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: ShamaAppBar(title: liveScreen.$1, showBackButton: true),
            body: liveScreen.$2,
          ),
        ),
      );
      return;
    }

    final (IconData icon, String title, String desc) = switch (key) {
      'admissions' => (
          Icons.how_to_reg_rounded,
          'Admissions',
          'Inquiries, registrations, and admission approvals.',
        ),
      'parents' => (
          Icons.family_restroom_rounded,
          'Parents',
          'Guardian directory and linked student wards.',
        ),
      'academics' => (
          Icons.menu_book_rounded,
          'Academics',
          'Classes, sections, subjects, and lesson plans.',
        ),
      'timetable' => (
          Icons.schedule_rounded,
          'Timetable',
          'Daily period schedule, subjects, and teachers.',
        ),
      'exams' => (
          Icons.assignment_turned_in_rounded,
          'Examinations',
          'Exam schedules, hall tickets, marks, and report cards.',
        ),
      'staff' => (
          Icons.badge_rounded,
          'Teachers & Staff',
          'Faculty directory, HR records, and leave requests.',
        ),
      'transport' => (
          Icons.directions_bus_rounded,
          'Transport',
          'Bus routes, stops, vehicles, and pickup logs.',
        ),
      'library' => (
          Icons.local_library_rounded,
          'Library',
          'Book catalog, issues, returns, and fines.',
        ),
      'communication' => (
          Icons.campaign_rounded,
          'Communication',
          'Circulars, announcements, SMS, and WhatsApp alerts.',
        ),
      'reports' => (
          Icons.analytics_rounded,
          'Reports',
          'Fee, attendance, admission, and academic reports.',
        ),
      _ => (
          Icons.grid_view_rounded,
          'Module',
          'This module is scheduled for the next rollout phase.',
        ),
    };

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: ShamaAppBar(title: title, showBackButton: true),
          body: ModulePlaceholderScreen(
            icon: icon,
            title: title,
            description: desc,
            phaseLabel: 'Next Phase',
          ),
        ),
      ),
    );
  }

  List<_ShellTab> _buildTabs({
    required PortalRole role,
    required FeatureFlagsState flags,
  }) {
    late final List<_ShellTab> tabs;

    final moreTab = _ShellTab(
      label: 'More',
      icon: Icons.grid_view_outlined,
      selectedIcon: Icons.grid_view_rounded,
      builder: (_) => MoreHubScreen(
        role: role,
        onOpenProfile: _openProfileScreen,
        onOpenModule: _openModulePlaceholder,
      ),
    );

    tabs = switch (role) {
      PortalRole.parent => [
          _ShellTab(
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            builder: (_) => DashboardScreen(
              onNavigateTab: (label) => _navigateToTabLabel(tabs, label),
              onOpenActionHub: () => _openHub(role, flags, tabs),
            ),
          ),
          _ShellTab(
            label: 'Fees',
            icon: Icons.currency_rupee_rounded,
            selectedIcon: Icons.currency_rupee_rounded,
            builder: (_) => const ParentFeesScreen(),
          ),
          _ShellTab(
            label: 'Attendance',
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.event_available_rounded,
            builder: (_) => const ParentAttendanceScreen(),
          ),
          _ShellTab(
            label: 'Notices',
            icon: Icons.campaign_outlined,
            selectedIcon: Icons.campaign_rounded,
            builder: (_) => const ParentNoticesScreen(),
          ),
          moreTab,
        ],
      PortalRole.student => [
          _ShellTab(
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            builder: (_) => StudentDashboardScreen(
              onNavigateTab: (label) => _navigateToTabLabel(tabs, label),
              onOpenModule: _openModulePlaceholder,
            ),
          ),
          _ShellTab(
            label: 'Timetable',
            icon: Icons.schedule_outlined,
            selectedIcon: Icons.schedule_rounded,
            builder: (_) => const StudentTimetableScreen(),
          ),
          _ShellTab(
            label: 'Homework',
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book_rounded,
            builder: (_) => const StudentHomeworkScreen(),
          ),
          _ShellTab(
            label: 'Attendance',
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.event_available_rounded,
            builder: (_) => const StudentAttendanceScreen(),
          ),
          moreTab,
        ],
      PortalRole.teacher => [
          _ShellTab(
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            builder: (_) => TeacherDashboardScreen(
              onNavigateTab: (label) => _navigateToTabLabel(tabs, label),
              onOpenModule: _openModulePlaceholder,
            ),
          ),
          _ShellTab(
            label: 'Timetable',
            icon: Icons.schedule_outlined,
            selectedIcon: Icons.schedule_rounded,
            builder: (_) => const MyTimetableScreen(),
          ),
          _ShellTab(
            label: 'Attendance',
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.event_available_rounded,
            builder: (_) => const TeacherAttendanceScreen(),
          ),
          _ShellTab(
            label: 'Classes',
            icon: Icons.groups_outlined,
            selectedIcon: Icons.groups_rounded,
            builder: (_) => const TeacherClassesScreen(),
          ),
          moreTab,
        ],
      PortalRole.admin => [
          _ShellTab(
            label: 'Home',
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            builder: (_) => DashboardScreen(
              onNavigateTab: (label) => _navigateToTabLabel(tabs, label),
              onOpenActionHub: () => _openHub(role, flags, tabs),
            ),
          ),
          _ShellTab(
            label: 'Students',
            icon: Icons.groups_outlined,
            selectedIcon: Icons.groups_rounded,
            builder: (_) => const StudentsDirectoryScreen(),
          ),
          _ShellTab(
            label: 'Attendance',
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.event_available_rounded,
            builder: (_) => const AttendanceOverviewScreen(),
          ),
          _ShellTab(
            label: 'Fees',
            icon: Icons.currency_rupee_rounded,
            selectedIcon: Icons.currency_rupee_rounded,
            builder: (_) => const FeesOverviewScreen(),
          ),
          moreTab,
        ],
    };

    return tabs;
  }

  void _openHub(
    PortalRole role,
    FeatureFlagsState flags,
    List<_ShellTab> tabs,
  ) {
    showQuickActionHubSheet(
      context: context,
      role: role,
      flags: flags,
      onNavigateTab: (label) => _navigateToTabLabel(tabs, label),
    );
  }

  String _initialsFromName(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return parts.isEmpty ? 'U' : parts;
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).session;
    final flags = ref.watch(featureFlagsProvider);
    final permissionsState = ref.watch(permissionsProvider);
    final branding = ref.watch(schoolBrandingProvider);
    final themeState = ref.watch(themeControllerProvider);
    final yearState = ref.watch(academicYearProvider);
    final apiBaseUrl = ref.watch(dioProvider).options.baseUrl;
    final role =
        permissionsState.resolveActivePortalRole(session?.roles ?? const []);
    final currentRoleId = permissionsState.activeRole?.roleId;
    if (_lastActiveRoleId != null &&
        currentRoleId != null &&
        _lastActiveRoleId != currentRoleId &&
        _selectedIndex != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedIndex = 0);
      });
    }
    _lastActiveRoleId = currentRoleId;

    final token = session?.accessToken;
    if (token != null &&
        permissionsState.roles.length > 1 &&
        _promptedRoleForToken != token) {
      _promptedRoleForToken = token;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        showRoleSwitcherSheet(
          context,
          ref,
          isInitialPrompt: true,
          onSwitched: () {
            if (mounted) setState(() => _selectedIndex = 0);
          },
        );
      });
    }

    final tabs = _buildTabs(role: role, flags: flags);
    final safeIndex = _selectedIndex >= tabs.length ? 0 : _selectedIndex;
    final noticeCount = ref.watch(noticesProvider).maybeWhen(
          data: (list) => list.length,
          orElse: () => 0,
        );

    final isHome = safeIndex == 0;
    final fallbackSchoolName = session?.tenant.schoolName.trim() ?? '';
    final schoolName = (branding.displayName?.trim().isNotEmpty == true)
        ? branding.displayName!.trim()
        : (fallbackSchoolName.isNotEmpty ? fallbackSchoolName : 'Shama ERP');
    final appBarTitle = isHome ? schoolName : tabs[safeIndex].label;
    final activeRoleLabel =
        (permissionsState.activeRole?.roleName.trim().isNotEmpty == true)
            ? permissionsState.activeRole!.roleName.trim()
            : role.displayName;
    final yearLabel = yearState.selectedYear?.yearName.trim() ?? '';
    final address = branding.formattedAddress;
    final appBarSubtitle = isHome
        ? (address.isNotEmpty
            ? address
            : (yearLabel.isNotEmpty
                ? '$activeRoleLabel · $yearLabel'
                : activeRoleLabel))
        : null;
    final logoUrl = branding.logoUrl ??
        resolveAssetUrl(themeState.tenantTheme.logoUrl, apiBaseUrl) ??
        resolveAssetUrl(session?.tenant.theme.logoUrl, apiBaseUrl);
    final resolvedAvatarUrl = resolveAssetUrl(session?.avatarUrl, apiBaseUrl);

    return Scaffold(
      extendBody: true,
      appBar: isHome
          ? null
          : ShamaAppBar(
              title: appBarTitle,
              avatarUrl: resolvedAvatarUrl,
              initials: _initialsFromName(session?.fullName ?? 'U'),
              showBackButton: true,
              onLeadingTap: () => setState(() => _selectedIndex = 0),
              onNotificationTap: () => _openModulePlaceholder('communication'),
              onAvatarTap: _openProfileScreen,
            ),
      body: Column(
        children: [
          if (isHome)
            ShamaCurvedHeader(
              title: appBarTitle,
              subtitle: appBarSubtitle,
              uppercaseSubtitle: address.isEmpty,
              logoUrl: logoUrl,
              schoolInitials: branding.initialsFor(schoolName),
              avatarUrl: resolvedAvatarUrl,
              initials: _initialsFromName(session?.fullName ?? 'U'),
              notificationCount: noticeCount,
              showOnlineIndicator: true,
              onLeadingTap: _openProfileScreen,
              onNotificationTap: () => _openModulePlaceholder('communication'),
              onAvatarTap: _openProfileScreen,
            ),
          const BroadcastBannerList(),
          Expanded(
            child: IndexedStack(
              index: safeIndex,
              children: tabs.map((t) => t.builder(context)).toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ShamaCurvedBottomNavBar(
        items: [
          for (final tab in tabs)
            ShamaNavItem(
              label: tab.label,
              icon: tab.icon,
              selectedIcon: tab.selectedIcon,
            ),
        ],
        selectedIndex: safeIndex,
        onSelect: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
