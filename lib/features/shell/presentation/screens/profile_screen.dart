import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/academic/academic_year_provider.dart';
import '../../../../core/auth/permissions_provider.dart';
import '../../../../core/feature_flags/feature_flag_service.dart';
import '../../../../core/network/dio_provider.dart';
import '../../../../core/platform/platform_status_provider.dart';
import '../../../../core/school/school_branding_provider.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_controller.dart';
import '../../../../core/utilities/asset_url.dart';
import '../../../../core/widgets/shama_app_bar.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/parent_child.dart';
import '../../domain/portal_role.dart';
import '../widgets/child_switcher_sheet.dart';
import 'theme_settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _biometricEnabled = false;
  bool _biometricLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricPreference();
  }

  Future<void> _loadBiometricPreference() async {
    final enabled =
        await ref.read(secureStorageProvider).isBiometricEnabled();
    if (!mounted) return;
    setState(() {
      _biometricEnabled = enabled;
      _biometricLoaded = true;
    });
  }

  Future<void> _toggleBiometric(bool value) async {
    setState(() => _biometricEnabled = value);
    await ref.read(secureStorageProvider).setBiometricEnabled(value);
  }

  Future<void> _refreshSchoolConfig() async {
    await Future.wait([
      ref.read(themeControllerProvider.notifier).fetchTenantTheme(),
      ref.read(schoolBrandingProvider.notifier).refresh(),
      ref.read(featureFlagsProvider.notifier).load(),
      ref.read(platformStatusProvider.notifier).refresh(),
      ref.read(permissionsProvider.notifier).refresh(),
      ref.read(academicYearProvider.notifier).load(),
    ]);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('School configuration refreshed.')),
    );
  }

  void _showRoleSwitcher(PermissionsState permsState) {
    if (permsState.roles.length <= 1) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Switch Active Role',
                style: Theme.of(ctx).textTheme.titleMedium,
              ),
            ),
            const Divider(height: 1),
            for (final r in permsState.roles)
              ListTile(
                leading: Icon(
                  r.roleId == permsState.activeRole?.roleId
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
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out of this device?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && mounted) {
      await ref.read(authControllerProvider.notifier).logout();
      if (mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).session;
    final themeState = ref.watch(themeControllerProvider);
    final permsState = ref.watch(permissionsProvider);
    final branding = ref.watch(schoolBrandingProvider);
    final yearState = ref.watch(academicYearProvider);
    final apiBaseUrl = ref.watch(dioProvider).options.baseUrl;
    final role =
        permsState.resolveActivePortalRole(session?.roles ?? const []);
    final selectedChild = ref.watch(
      parentChildrenProvider.select((s) => s.selectedChild),
    );
    final scheme = Theme.of(context).colorScheme;
    final avatarUrl = resolveAssetUrl(session?.avatarUrl, apiBaseUrl) ?? '';
    final fullAddress = branding.fullAddress;
    final activeRoleLabel =
        (permsState.activeRole?.roleName.trim().isNotEmpty == true)
            ? permsState.activeRole!.roleName.trim()
            : role.displayName;
    final initials = (session?.fullName ?? 'U')
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: avatarUrl.isNotEmpty
                      ? Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              initials.isEmpty ? 'U' : initials,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            initials.isEmpty ? 'U' : initials,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: scheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session?.fullName ?? 'User',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        session?.email.isNotEmpty == true
                            ? session!.email
                            : (session?.userName ?? ''),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(activeRoleLabel),
                          ),
                          if (session?.tenant.schoolCode.isNotEmpty == true)
                            Chip(
                              visualDensity: VisualDensity.compact,
                              label: Text(session!.tenant.schoolCode),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'School & Role',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.apartment_rounded),
                title: Text(
                  (branding.displayName?.trim().isNotEmpty == true)
                      ? branding.displayName!.trim()
                      : (session?.tenant.schoolName ?? 'School'),
                ),
                subtitle: Text(
                  fullAddress.isNotEmpty
                      ? fullAddress
                      : (yearState.selectedYear != null
                          ? 'Academic Year: ${yearState.selectedYear!.yearName}'
                          : (session?.tenant.schoolCode ?? '')),
                ),
              ),
              if (permsState.roles.length > 1) ...[
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Switch Active Role'),
                  subtitle: Text(activeRoleLabel),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showRoleSwitcher(permsState),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (role == PortalRole.parent) ...[
          Text(
            'Family',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            child: ListTile(
              leading: const Icon(Icons.switch_account_rounded),
              title: const Text('Switch Child'),
              subtitle: Text(
                selectedChild != null
                    ? '${selectedChild.fullName} • ${selectedChild.classLabel}'
                    : 'No linked child selected',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => showChildSwitcherSheet(context, ref),
            ),
          ),
          const SizedBox(height: 18),
        ],
        Text(
          'Appearance',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Theme Mode',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon:
                                Icon(Icons.brightness_auto_rounded, size: 16),
                            label: Text('System', maxLines: 1, softWrap: false),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 16),
                            label: Text('Light', maxLines: 1, softWrap: false),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 16),
                            label: Text('Dark', maxLines: 1, softWrap: false),
                          ),
                        ],
                        selected: {themeState.themeMode},
                        onSelectionChanged: (selection) {
                          ref
                              .read(themeControllerProvider.notifier)
                              .setThemeMode(selection.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.brand.brandStrong,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Icon(
                    Icons.palette_rounded,
                    color: context.brand.onBrandStrong,
                    size: 18,
                  ),
                ),
                title: const Text(
                  'Dynamic Theme',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  permsState.hasPermission('SCH_THEME', 'EDIT')
                      ? 'Presets & custom school colors (synced with web)'
                      : 'View school brand theme & appearance mode',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const Scaffold(
                        appBar: ShamaAppBar(
                          title: 'Dynamic Theme',
                          showBackButton: true,
                        ),
                        body: ThemeSettingsScreen(),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Security & System',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint_rounded),
                title: const Text('Biometric Unlock'),
                subtitle: const Text('Require fingerprint or face on resume'),
                value: _biometricEnabled,
                onChanged: _biometricLoaded ? _toggleBiometric : null,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.sync_rounded),
                title: const Text('Refresh School Config'),
                subtitle: const Text('Reload theme, feature flags & notices'),
                onTap: _refreshSchoolConfig,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.logout_rounded, color: scheme.error),
                title: Text(
                  'Sign Out',
                  style: TextStyle(
                    color: scheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: _confirmLogout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
