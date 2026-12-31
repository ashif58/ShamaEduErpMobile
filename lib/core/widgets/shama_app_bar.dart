import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Clean neutral sub-page AppBar driven by [DynamicBrandPalette].
///
/// Mirrors the reference sub-page header (e.g. Attendance, Students, Fees):
/// - Clean light/dark surface background matching scaffold
/// - Back arrow leading button
/// - Bold page title
/// - Trailing notification bell (badge hidden when 0) + brand-tinted avatar
class ShamaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ShamaAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.uppercaseSubtitle = false,
    this.logoUrl,
    this.schoolInitials = 'SE',
    this.avatarUrl,
    this.initials = '',
    this.notificationCount = 0,
    this.showBackButton = false,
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
  final bool showBackButton;
  final bool showOnlineIndicator;
  final VoidCallback? onLeadingTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;
  final List<Widget> extraActions;

  @override
  Size get preferredSize => const Size.fromHeight(AppDimensions.appBarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brand;
    final bg = brand.subPageHeaderBg;
    final fg = brand.onSubPageHeader;
    final primaryAccent = brand.brandAccent;
    final avatarBg = brand.avatarBg;
    final avatarFg = brand.onAvatar;
    final trimmedLogo = logoUrl?.trim() ?? '';
    final trimmedAvatar = avatarUrl?.trim() ?? '';
    final isDarkHeader = theme.brightness == Brightness.dark;

    Widget buildLogoFallback() => Center(
          child: Text(
            schoolInitials.isEmpty ? 'SE' : schoolInitials,
            maxLines: 1,
            style: theme.textTheme.labelLarge?.copyWith(
              color: primaryAccent,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        );

    final leadingWidget = showBackButton
        ? IconButton(
            onPressed: onLeadingTap ?? () => Navigator.of(context).maybePop(),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: fg,
              size: 24,
            ),
            tooltip: 'Back',
          )
        : Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md, right: 2),
            child: Center(
              child: InkWell(
                onTap: onLeadingTap,
                borderRadius: BorderRadius.circular(12),
                child: Tooltip(
                  message: title,
                  child: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isDarkHeader ? AppColors.darkCard : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDarkHeader
                            ? Colors.white.withValues(alpha: 0.16)
                            : brand.brandBorder,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: trimmedLogo.isNotEmpty
                        ? Image.network(
                            trimmedLogo,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => buildLogoFallback(),
                          )
                        : buildLogoFallback(),
                  ),
                ),
              ),
            ),
          );

    final displaySubtitle = subtitle?.trim() ?? '';

    return AppBar(
      backgroundColor: bg,
      foregroundColor: fg,
      systemOverlayStyle: isDarkHeader
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      toolbarHeight: AppDimensions.appBarHeight,
      elevation: 0,
      leadingWidth: showBackButton ? 52 : 60,
      leading: leadingWidget,
      titleSpacing: showBackButton ? 4 : 6,
      title: Column(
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
          if (displaySubtitle.isNotEmpty)
            Text(
              uppercaseSubtitle
                  ? displaySubtitle.toUpperCase()
                  : displaySubtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: fg.withValues(alpha: 0.74),
                fontSize: uppercaseSubtitle ? 11 : 12,
                letterSpacing: uppercaseSubtitle ? 0.55 : 0.05,
                fontWeight:
                    uppercaseSubtitle ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
        ],
      ),
      actions: [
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
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    constraints: const BoxConstraints(minWidth: 18),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: bg, width: 1.5),
                    ),
                    child: Text(
                      notificationCount > 99 ? '99+' : '$notificationCount',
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
        if (onAvatarTap != null ||
            trimmedAvatar.isNotEmpty ||
            initials.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md, left: 4),
            child: InkWell(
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
                        color: avatarBg,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDarkHeader
                              ? Colors.white.withValues(alpha: 0.28)
                              : brand.brandBorder,
                          width: 1.2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: trimmedAvatar.isNotEmpty
                          ? Image.network(
                              trimmedAvatar,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  initials.isEmpty ? 'U' : initials,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: avatarFg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                initials.isEmpty ? 'U' : initials,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: avatarFg,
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
                            border: Border.all(color: bg, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
