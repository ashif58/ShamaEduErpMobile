import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum ShamaBadgeVariant { active, pending, danger, info, neutral }

/// Executive dark navy hero card with high-contrast tenant primary accents.
/// Always passes WCAG contrast checks regardless of the school's brand color.
class ShamaHeroCard extends StatelessWidget {
  const ShamaHeroCard({
    super.key,
    required this.greeting,
    required this.title,
    this.subtitle,
    this.badges = const [],
    this.trailing,
  });

  final String greeting;
  final String title;
  final String? subtitle;
  final List<ShamaHeroBadgeData> badges;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final onPrimary = AppColors.onColorFor(primary);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroStart, AppColors.heroMid],
        ),
        borderRadius: BorderRadius.circular(AppRadii.hero),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.heroStart.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -36,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primary.withValues(alpha: 0.16),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          greeting,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.72),
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color:
                                          Colors.white.withValues(alpha: 0.68),
                                    ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.md),
                    trailing!,
                  ],
                ],
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (var i = 0; i < badges.length; i++)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: i == 0
                              ? primary
                              : Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              badges[i].icon,
                              size: 14,
                              color: i == 0 ? onPrimary : Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              badges[i].label,
                              style: TextStyle(
                                color: i == 0 ? onPrimary : Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class ShamaHeroBadgeData {
  const ShamaHeroBadgeData({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// Consistent section heading with an optional trailing action link.
class ShamaSectionHeader extends StatelessWidget {
  const ShamaSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppColors.readableAccent(scheme.primary, scheme.brightness);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: accent,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel!,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
      ],
    );
  }
}

/// Mirrors web `.status-badge` with a crisp dot indicator.
class ShamaStatusBadge extends StatelessWidget {
  const ShamaStatusBadge({
    super.key,
    required this.label,
    required this.variant,
  });

  final String label;
  final ShamaBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (Color bg, Color fg, Color dot) = switch (variant) {
      ShamaBadgeVariant.active => (
          const Color(0xFF22C55E).withValues(alpha: isDark ? 0.18 : 0.12),
          isDark ? const Color(0xFF4ADE80) : AppColors.successText,
          const Color(0xFF22C55E),
        ),
      ShamaBadgeVariant.pending => (
          const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.18 : 0.12),
          isDark ? const Color(0xFFFBBF24) : AppColors.warningText,
          const Color(0xFFF59E0B),
        ),
      ShamaBadgeVariant.danger => (
          const Color(0xFFEF4444).withValues(alpha: isDark ? 0.18 : 0.12),
          isDark ? const Color(0xFFF87171) : AppColors.dangerText,
          const Color(0xFFEF4444),
        ),
      ShamaBadgeVariant.info => (
          AppColors.info.withValues(alpha: isDark ? 0.18 : 0.14),
          isDark ? AppColors.info : AppColors.infoText,
          AppColors.info,
        ),
      ShamaBadgeVariant.neutral => (
          Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.4),
          Theme.of(context).colorScheme.onSurfaceVariant,
          Theme.of(context).colorScheme.onSurfaceVariant,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.badge),
        border: Border.all(color: dot.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
          ),
        ],
      ),
    );
  }
}

class ShamaQuickActionItem {
  const ShamaQuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.accentColor,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Color? accentColor;
  final int badgeCount;
  final VoidCallback onTap;
}

/// Compact quick-action grid matching executive ERP mobile patterns.
/// Supports configurable column counts, subtle theme-aware borders, and
/// non-truncating labels on narrow mobile screens.
class ShamaQuickActionGrid extends StatelessWidget {
  const ShamaQuickActionGrid({
    super.key,
    required this.items,
    this.crossAxisCount = 4,
    this.mainAxisExtent = 82,
    this.spacing = AppSpacing.sm,
    this.compact = false,
  });

  final List<ShamaQuickActionItem> items;
  final int crossAxisCount;
  final double mainAxisExtent;
  final double spacing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final defaultAccent = AppColors.readableAccent(
      scheme.primary,
      scheme.brightness,
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tileBorder = isDark
        ? scheme.outlineVariant.withValues(alpha: 0.7)
        : scheme.outlineVariant;

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        mainAxisExtent: mainAxisExtent,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final tint = item.accentColor ?? defaultAccent;
        final iconBoxSize = compact ? 40.0 : 38.0;

        return Material(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: InkWell(
            onTap: item.onTap,
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 3 : 6,
                vertical: compact ? 6 : 8,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.card),
                border: Border.all(
                  color: tileBorder,
                  width: 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: iconBoxSize,
                        height: iconBoxSize,
                        decoration: BoxDecoration(
                          color: tint.withValues(alpha: isDark ? 0.18 : 0.11),
                          borderRadius:
                              BorderRadius.circular(AppRadii.control),
                        ),
                        child: Icon(
                          item.icon,
                          size: compact ? 20 : 19,
                          color: tint,
                        ),
                      ),
                      if (item.badgeCount > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                              border: Border.all(
                                color: scheme.surface,
                                width: 1.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.badgeCount > 99
                                  ? '99+'
                                  : '${item.badgeCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: compact ? 5 : 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      item.label,
                      maxLines: 1,
                      softWrap: false,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: compact ? 11 : 12,
                            fontWeight: FontWeight.w500,
                            color: scheme.onSurface,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Clean reusable KPI tile ready for Phase B live database metrics.
class ShamaKpiTile extends StatelessWidget {
  const ShamaKpiTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.helperText,
    this.accentColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? helperText;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = accentColor ??
        AppColors.readableAccent(scheme.primary, scheme.brightness);

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.card),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(icon, size: 17, color: tint),
                  ),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              if (helperText != null && helperText!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  helperText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: tint,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Clean zero-state card — never displays hardcoded/fake demo data.
class ShamaEmptyState extends StatelessWidget {
  const ShamaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: scheme.outlineVariant.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(AppRadii.control),
              ),
              child: Icon(icon, size: 21, color: scheme.onSurfaceVariant),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: onAction,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(actionLabel!),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
