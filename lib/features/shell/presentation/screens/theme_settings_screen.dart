import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/permissions_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/tenant_theme.dart';
import '../../../../core/theme/theme_controller.dart';

/// Dynamic Theme studio mirroring the web app's theme presets and reference design.
///
/// - Every user can toggle `Light / Dark / System` locally.
/// - School admins with `SCH_THEME:EDIT` can also switch Brand Theme presets or
///   apply Custom Theme hex colors, persisted via `PUT /api/tenant/theme` so
///   web and mobile remain synchronized.
class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  Future<void> _selectPreset(
    BuildContext context,
    WidgetRef ref,
    BrandThemePreset preset,
    bool canManageTheme,
  ) async {
    if (!canManageTheme) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Only administrators with Theme Edit permission can change the school brand theme.',
          ),
        ),
      );
      return;
    }

    final ok = await ref
        .read(themeControllerProvider.notifier)
        .applyAndSavePreset(preset);
    if (!context.mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${preset.name} theme synced with web.')),
      );
    } else {
      final err = ref.read(themeControllerProvider).saveError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err ?? 'Failed to save theme.')),
      );
    }
  }

  void _openCustomThemeSheet(BuildContext context, WidgetRef ref) {
    final current = ref.read(themeControllerProvider).tenantTheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _CustomThemeSheet(initialConfig: current),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeControllerProvider);
    final perms = ref.watch(permissionsProvider);
    final canManageTheme = perms.hasPermission('SCH_THEME', 'EDIT');
    final brand = context.brand;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xxl + 12,
      ),
      children: [
        // Live mini preview card
        _ThemePreviewCard(
          brand: brand,
          isSaving: themeState.isSaving,
          canManageTheme: canManageTheme,
        ),
        const SizedBox(height: AppSpacing.xl),

        // Theme Mode section
        Text(
          'Theme Mode',
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            _ModeCard(
              label: 'Light',
              icon: Icons.light_mode_rounded,
              selected: themeState.themeMode == ThemeMode.light,
              onTap: () => ref
                  .read(themeControllerProvider.notifier)
                  .setThemeMode(ThemeMode.light),
            ),
            const SizedBox(width: AppSpacing.sm),
            _ModeCard(
              label: 'Dark',
              icon: Icons.dark_mode_rounded,
              selected: themeState.themeMode == ThemeMode.dark,
              onTap: () => ref
                  .read(themeControllerProvider.notifier)
                  .setThemeMode(ThemeMode.dark),
            ),
            const SizedBox(width: AppSpacing.sm),
            _ModeCard(
              label: 'System',
              icon: Icons.desktop_windows_rounded,
              selected: themeState.themeMode == ThemeMode.system,
              onTap: () => ref
                  .read(themeControllerProvider.notifier)
                  .setThemeMode(ThemeMode.system),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // Brand Theme presets section
        Row(
          children: [
            Expanded(
              child: Text(
                'Brand Theme',
                style:
                    textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: brand.brandSoftBg,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                canManageTheme ? 'Synced with Web' : 'School Managed',
                style: TextStyle(
                  color: brand.brandAccent,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final preset in BrandThemePreset.presets) ...[
          _PresetTile(
            preset: preset,
            selected: preset.matches(themeState.tenantTheme),
            enabled: canManageTheme && !themeState.isSaving,
            onTap: () => _selectPreset(context, ref, preset, canManageTheme),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],

        if (canManageTheme) ...[
          const SizedBox(height: AppSpacing.sm),
          Material(
            color: brand.brandSoftBg,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: themeState.isSaving
                  ? null
                  : () => _openCustomThemeSheet(context, ref),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md + 2,
                  vertical: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: brand.brandBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: brand.brandStrong,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.palette_rounded,
                        color: brand.onBrandStrong,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Custom Theme',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Use your school brand hex colors',
                            style: textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: brand.brandAccent,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  const _ThemePreviewCard({
    required this.brand,
    required this.isSaving,
    required this.canManageTheme,
  });

  final DynamicBrandPalette brand;
  final bool isSaving;
  final bool canManageTheme;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [brand.heroStart, brand.heroEnd],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: brand.onHero.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: brand.onHero.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Icon(
                    Icons.palette_rounded,
                    size: 16,
                    color: brand.onHero,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dynamic Theme',
                        style: TextStyle(
                          color: brand.onHero,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        isSaving
                            ? 'Syncing with web...'
                            : (canManageTheme
                                ? 'Changes update web & mobile instantly'
                                : 'Follows your school web theme'),
                        style: TextStyle(
                          color: brand.onHero.withValues(alpha: 0.78),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSaving)
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: brand.onHero,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: brand.brandStrong,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Active Pill',
                    style: TextStyle(
                      color: brand.onBrandStrong,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.home_rounded,
                      size: 18,
                      color: brand.brandAccent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Home',
                      style: TextStyle(
                        color: brand.brandAccent,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      Icons.groups_outlined,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Students',
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: Material(
        color: selected ? brand.brandSoftBg : scheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? brand.brandAccent : scheme.outlineVariant,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: selected ? brand.brandAccent : scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? brand.brandAccent : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.preset,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final BrandThemePreset preset;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final swatch = preset.parsedSidebar;
    final accentSwatch = preset.parsedPrimary;

    return Opacity(
      opacity: enabled || selected ? 1.0 : 0.72,
      child: Material(
        color: selected
            ? swatch.withValues(alpha: isDark ? 0.24 : 0.11)
            : scheme.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? swatch : scheme.outlineVariant,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                // Dual swatch matching web sidebar + primary colors
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [swatch, accentSwatch],
                      stops: const [0.55, 0.55],
                    ),
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight:
                                  selected ? FontWeight.w800 : FontWeight.w600,
                            ),
                      ),
                      Text(
                        preset.subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontSize: 11.5,
                            ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    color: isDark ? accentSwatch : swatch,
                    size: 22,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomThemeSheet extends ConsumerStatefulWidget {
  const _CustomThemeSheet({required this.initialConfig});

  final TenantThemeConfig initialConfig;

  @override
  ConsumerState<_CustomThemeSheet> createState() => _CustomThemeSheetState();
}

class _CustomThemeSheetState extends ConsumerState<_CustomThemeSheet> {
  late final TextEditingController _primaryCtrl;
  late final TextEditingController _sidebarCtrl;
  late final TextEditingController _accentCtrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _primaryCtrl = TextEditingController(
      text: widget.initialConfig.primaryColor ?? '#A0CF1A',
    );
    _sidebarCtrl = TextEditingController(
      text: widget.initialConfig.sidebarColor ?? '#1E5128',
    );
    _accentCtrl = TextEditingController(
      text: widget.initialConfig.accentColor ?? '#1E5128',
    );
  }

  @override
  void dispose() {
    _primaryCtrl.dispose();
    _sidebarCtrl.dispose();
    _accentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final p = _primaryCtrl.text.trim();
    final s = _sidebarCtrl.text.trim();
    final a = _accentCtrl.text.trim();

    if (TenantThemeConfig.parseHexColor(p) == null ||
        TenantThemeConfig.parseHexColor(s) == null ||
        TenantThemeConfig.parseHexColor(a) == null) {
      setState(() => _error = 'Enter valid 6-digit hex colors (e.g. #1E5128).');
      return;
    }

    final ok = await ref
        .read(themeControllerProvider.notifier)
        .saveTenantThemeOverride(
          TenantThemeConfig(
            primaryColor: p.toUpperCase(),
            sidebarColor: s.toUpperCase(),
            accentColor: a.toUpperCase(),
          ),
        );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Custom theme saved & synced with web.')),
      );
    } else {
      setState(
        () => _error = ref.read(themeControllerProvider).saveError ??
            'Could not save custom theme.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = ref.watch(themeControllerProvider).isSaving;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Custom School Theme',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Enter your school brand colors in #RRGGBB format.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          _HexInputField(
            label: 'Primary / Accent Highlight',
            controller: _primaryCtrl,
            onChanged: () => setState(() => _error = null),
          ),
          const SizedBox(height: 12),
          _HexInputField(
            label: 'Header / Sidebar Brand Color',
            controller: _sidebarCtrl,
            onChanged: () => setState(() => _error = null),
          ),
          const SizedBox(height: 12),
          _HexInputField(
            label: 'Secondary Accent',
            controller: _accentCtrl,
            onChanged: () => setState(() => _error = null),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: AppDimensions.buttonHeight,
            child: FilledButton(
              onPressed: isSaving ? null : _save,
              child: Text(isSaving ? 'Saving...' : 'Save & Sync with Web'),
            ),
          ),
        ],
      ),
    );
  }
}

class _HexInputField extends StatelessWidget {
  const _HexInputField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final preview =
        TenantThemeConfig.parseHexColor(controller.text) ?? Colors.transparent;

    return TextField(
      controller: controller,
      textCapitalization: TextCapitalization.characters,
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: label,
        hintText: '#1E5128',
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: preview,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
          ),
        ),
      ),
    );
  }
}
