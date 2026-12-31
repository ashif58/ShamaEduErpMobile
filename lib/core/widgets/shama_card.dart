import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Standard rounded card respecting the backend-configured card radius & border.
class ShamaCard extends StatelessWidget {
  const ShamaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.backgroundColor,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cardShape = Theme.of(context).cardTheme.shape;
    final borderRadius = cardShape is RoundedRectangleBorder
        ? cardShape.borderRadius
        : BorderRadius.circular(AppRadius.card);
    final resolvedRadius = borderRadius is BorderRadius
        ? borderRadius
        : BorderRadius.circular(AppRadius.card);

    final defaultBorder = scheme.outlineVariant;

    return Material(
      color: backgroundColor ?? scheme.surface,
      borderRadius: resolvedRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: resolvedRadius,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: resolvedRadius,
            border: Border.all(
              color: borderColor ?? defaultBorder,
              width: 1.0,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
