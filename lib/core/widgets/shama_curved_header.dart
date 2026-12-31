import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Curved dynamic brand header for the Home dashboard, driven entirely by
/// [DynamicBrandPalette] (synced from the web tenant theme).
///
/// Layout intentionally omits any hamburger menu icon:
/// - Leading: school logo (with initials fallback) + school name + subtitle/address.
/// - Trailing: optional extra actions, notification bell with badge (hidden when 0),
///   and circular user avatar with subtle translucent border.
class ShamaCurvedHeader extends StatelessWidget {
  const ShamaCurvedHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.uppercaseSubtitle = false,
    this.logoUrl,
    this.schoolInitials = 'SE',
    this.avatarUrl,
    this.initials = 'U',
    this.notificationCount = 0,
    this.showOnlineIndicator = false,
    this.onLeadingTap,
    this.onNotificationTap,
    this.onAvatarTap,
    this.extraActions = const [],
  });

  final String title;
  final String? subtitle;
  final bool uppercaseSubtitle;
  final String? logoUrl;
  final String schoolInitials;
  final String? avatarUrl;
  final String initials;
  final int notificationCount;
  final bool showOnlineIndicator;
  final VoidCallback? onLeadingTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;
  final List<Widget> extraActions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final topPadding = MediaQuery.paddingOf(context).top;
    final fg = brand.onHero;
    final isHeroDark = brand.isHeroDark;
    final trimmedLogo = logoUrl?.trim() ?? '';
    final trimmedAvatar = avatarUrl?.trim() ?? '';
    final displaySubtitle = subtitle?.trim() ?? '';

    final overlayStyle = isHeroDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;

    Widget buildLogoFallback({required bool onLightBox}) => Center(
          child: Text(
            schoolInitials.isEmpty ? 'SE' : schoolInitials,
            maxLines: 1,
            style: theme.textTheme.labelLarge?.copyWith(
              color: onLightBox
                  ? brand.brandStrong
                  : (isHeroDark ? Colors.white : brand.brandStrong),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: ClipPath(
        clipper: const _HeaderContourClipper(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [brand.heroStart, brand.heroEnd],
            ),
          ),
          child: Stack(
            children: [
              // Subtle layered ribbon highlight sweeping across bottom-right
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _HeaderHighlightPainter(
                      color: (isHeroDark ? Colors.white : Colors.black)
                          .withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  topPadding + AppSpacing.sm + 2,
                  AppSpacing.md,
                  26,
                ),
                child: Row(
                  children: [
                    // School logo mark (NO hamburger menu icon)
                    InkWell(
                      onTap: onLeadingTap,
                      borderRadius: BorderRadius.circular(12),
                      child: Tooltip(
                        message: title,
                        child: Container(
                          width: 42,
                          height: 42,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: fg.withValues(alpha: 0.24),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: trimmedLogo.isNotEmpty
                              ? Image.network(
                                  trimmedLogo,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) =>
                                      buildLogoFallback(onLightBox: true),
                                )
                              : buildLogoFallback(onLightBox: true),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    // School name & subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: fg,
                              fontWeight: FontWeight.w600,
                              height: 1.2,
                            ),
                          ),
                          if (displaySubtitle.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              uppercaseSubtitle
                                  ? displaySubtitle.toUpperCase()
                                  : displaySubtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: fg.withValues(alpha: 0.84),
                                fontSize: uppercaseSubtitle ? 11 : 12,
                                letterSpacing: uppercaseSubtitle ? 0.6 : 0.05,
                                height: 1.25,
                                fontWeight: uppercaseSubtitle
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    ...extraActions,
                    if (onNotificationTap != null)
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            onPressed: onNotificationTap,
                            tooltip: 'Notifications',
                            icon: Icon(
                              Icons.notifications_none_rounded,
                              color: fg,
                              size: 24,
                            ),
                          ),
                          if (notificationCount > 0)
                            Positioned(
                              right: 7,
                              top: 7,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                constraints: const BoxConstraints(minWidth: 18),
                                decoration: BoxDecoration(
                                  color: AppColors.danger,
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.pill),
                                  border: Border.all(
                                    color: brand.heroStart,
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  notificationCount > 99
                                      ? '99+'
                                      : '$notificationCount',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.tabular(
                                    theme.textTheme.labelSmall?.copyWith(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      height: 1.1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    const SizedBox(width: 2),
                    InkWell(
                      onTap: onAvatarTap,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: Tooltip(
                        message: 'Profile & Settings',
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: brand.avatarBg,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: fg.withValues(alpha: 0.72),
                                  width: 1.6,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: trimmedAvatar.isNotEmpty
                                  ? Image.network(
                                      trimmedAvatar,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Center(
                                        child: Text(
                                          initials.isEmpty ? 'U' : initials,
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            color: brand.onAvatar,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        initials.isEmpty ? 'U' : initials,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          color: brand.onAvatar,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                            ),
                            if (showOnlineIndicator)
                              Positioned(
                                right: -1,
                                bottom: -1,
                                child: Container(
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: AppColors.success,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: brand.heroEnd,
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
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
  }
}

/// Exact header bottom contour matching the reference design:
/// - Smooth rounded corner on the far left leading into a flat horizontal edge.
/// - Sweeping concave curve dipping gently down only on the right side
///   beneath the notification bell and avatar, then lifting slightly at the edge.
class _HeaderContourClipper extends CustomClipper<Path> {
  const _HeaderContourClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    const flatYOffset = 18.0; // height of the rounded white lip on the left
    final flatY = h - flatYOffset;

    final path = Path()
      ..lineTo(0, h)
      // Left rounded corner rising smoothly up into the flat horizontal edge
      ..quadraticBezierTo(0, flatY, 26, flatY)
      // Crisp straight horizontal seam across left-center
      ..lineTo(w * 0.56, flatY)
      // Smooth S-curve dipping down on the right side beneath bell & avatar
      ..cubicTo(
        w * 0.72,
        flatY,
        w * 0.78,
        h + 2,
        w * 0.90,
        h - 1,
      )
      ..quadraticBezierTo(
        w * 0.96,
        h - 2,
        w,
        h - 10,
      )
      ..lineTo(w, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Subtle translucent diagonal swoosh inside the right side of the header
/// matching the soft layered depth behind the right curve.
class _HeaderHighlightPainter extends CustomPainter {
  const _HeaderHighlightPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final swoosh = Path()
      ..moveTo(w * 0.58, h)
      ..quadraticBezierTo(w * 0.76, h * 0.56, w, h * 0.36)
      ..lineTo(w, h)
      ..close();

    canvas.drawPath(swoosh, paint);
  }

  @override
  bool shouldRepaint(covariant _HeaderHighlightPainter oldDelegate) =>
      oldDelegate.color != color;
}
