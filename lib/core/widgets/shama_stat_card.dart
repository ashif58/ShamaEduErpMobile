import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum ShamaStatTone { mint, ice, sky, amber, peach, rose, indigo }

/// Soft pastel KPI stat card matching the SHAMA mobile reference layout.
class ShamaStatCard extends StatelessWidget {
  const ShamaStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
    this.pillLabel,
    this.tone = ShamaStatTone.mint,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;
  final String? pillLabel;
  final ShamaStatTone tone;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;

    final (Color bg, Color accent, Color pillBg) = switch (tone) {
      ShamaStatTone.mint => (
          isDark ? const Color(0xFF13261E) : AppColors.successBg,
          isDark ? const Color(0xFF4ADE80) : AppColors.successText,
          isDark
              ? AppColors.success.withValues(alpha: 0.22)
              : const Color(0xFFD5F1E3),
        ),
      ShamaStatTone.ice => (
          isDark ? const Color(0xFF18222E) : AppColors.iceBg,
          isDark ? const Color(0xFF94A3B8) : AppColors.iceText,
          isDark
              ? AppColors.success.withValues(alpha: 0.22)
              : AppColors.successBg,
        ),
      ShamaStatTone.sky => (
          isDark ? const Color(0xFF132330) : AppColors.infoBg,
          isDark ? const Color(0xFF5BC0EB) : AppColors.infoText,
          isDark
              ? AppColors.info.withValues(alpha: 0.22)
              : const Color(0xFFD3EBF6),
        ),
      ShamaStatTone.amber => (
          isDark ? const Color(0xFF282012) : AppColors.warningBg,
          isDark ? const Color(0xFFFBBF24) : AppColors.warningText,
          isDark
              ? AppColors.warning.withValues(alpha: 0.22)
              : const Color(0xFFFDE8BE),
        ),
      ShamaStatTone.peach => (
          isDark ? const Color(0xFF2A1C13) : AppColors.peachBg,
          isDark ? const Color(0xFFFB923C) : AppColors.peachText,
          isDark
              ? AppColors.warning.withValues(alpha: 0.22)
              : const Color(0xFFFCE0C8),
        ),
      ShamaStatTone.rose => (
          isDark ? const Color(0xFF2B161B) : AppColors.dangerBg,
          isDark ? const Color(0xFFFB7185) : AppColors.dangerText,
          isDark
              ? AppColors.danger.withValues(alpha: 0.22)
              : const Color(0xFFFBD5DA),
        ),
      ShamaStatTone.indigo => (
          isDark ? const Color(0xFF1D1A30) : AppColors.purpleBg,
          isDark ? const Color(0xFFA78BFA) : AppColors.purple,
          isDark
              ? AppColors.purple.withValues(alpha: 0.22)
              : const Color(0xFFE3DFFC),
        ),
    };

    final radius = BorderRadius.circular(AppRadius.card);

    return Material(
      color: bg,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md + 2),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: isDark
                  ? accent.withValues(alpha: 0.28)
                  : accent.withValues(alpha: 0.20),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isDark
                                ? scheme.onSurface
                                : accent.withValues(alpha: 0.92),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: isDark ? 0.18 : 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: accent),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.metric(
                  context,
                  color: valueColor ?? scheme.onSurface,
                ),
              ),
              if (pillLabel != null && pillLabel!.isNotEmpty) ...[
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    pillLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: tone == ShamaStatTone.ice
                          ? (isDark
                              ? const Color(0xFF4ADE80)
                              : AppColors.successText)
                          : accent,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                        fontSize: 10.5,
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
