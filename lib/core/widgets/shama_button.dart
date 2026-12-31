import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum ShamaButtonVariant { primary, accent, outlined, ghost }

/// Dynamic reusable button consuming `Theme.of(context).colorScheme`.
class ShamaButton extends StatelessWidget {
  const ShamaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = ShamaButtonVariant.primary,
    this.isLoading = false,
    this.isCompact = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final ShamaButtonVariant variant;
  final bool isLoading;
  final bool isCompact;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final height = isCompact
        ? AppDimensions.compactButtonHeight
        : AppDimensions.buttonHeight;
    final padding = EdgeInsets.symmetric(
      horizontal: isCompact ? AppSpacing.md : AppSpacing.lg,
    );
    final radius =
        BorderRadius.circular(isCompact ? AppRadius.pill : AppRadius.control);
    final effectiveOnPressed = isLoading ? null : onPressed;

    final (Color bg, Color fg, BorderSide? side) = switch (variant) {
      ShamaButtonVariant.primary => (
          scheme.primary,
          AppColors.onColorFor(scheme.primary),
          null,
        ),
      ShamaButtonVariant.accent => (
          scheme.secondary,
          AppColors.onColorFor(scheme.secondary),
          null,
        ),
      ShamaButtonVariant.outlined => (
          scheme.surface,
          scheme.onSurface,
          BorderSide(color: scheme.outlineVariant),
        ),
      ShamaButtonVariant.ghost => (
          Colors.transparent,
          AppColors.readableAccent(scheme.primary, scheme.brightness),
          null,
        ),
    };

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: fg,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ] else if (icon != null) ...[
          Icon(icon, size: isCompact ? 16 : 18, color: fg),
          const SizedBox(width: AppSpacing.xs + 2),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: fg,
                  fontSize: isCompact ? 12.5 : 13.5,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        if (trailingIcon != null && !isLoading) ...[
          const SizedBox(width: AppSpacing.xs),
          Icon(trailingIcon, size: 18, color: fg),
        ],
      ],
    );

    final button = Material(
      color: bg,
      borderRadius: radius,
      child: InkWell(
        onTap: effectiveOnPressed,
        borderRadius: radius,
        child: Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            border: side != null ? Border.fromBorderSide(side) : null,
          ),
          child: child,
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
