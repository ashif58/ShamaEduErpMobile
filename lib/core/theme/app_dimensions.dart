/// Strict 4px spacing & sizing scale used across all SHAMA mobile screens.
class AppDimensions {
  const AppDimensions._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static const double appBarHeight = 64;
  static const double buttonHeight = 46;
  static const double compactButtonHeight = 36;
  static const double bottomNavHeight = 68;
  static const double bottomNavOverhang = 24;
  static const double bottomNavBubbleSize = 52;
  static const double bottomNavNotchGap = 6;
  static const double bottomBarClearance = 32;
  static const double iconContainerSm = 32;
  static const double iconContainerMd = 40;
  static const double iconContainerLg = 48;
  static const double maxContentWidth = 600;
}

/// Alias preserving compatibility with existing `AppSpacing` references.
class AppSpacing {
  const AppSpacing._();

  static const double xs = AppDimensions.xs;
  static const double sm = AppDimensions.sm;
  static const double md = AppDimensions.md;
  static const double lg = AppDimensions.lg;
  static const double xl = AppDimensions.xl;
  static const double xxl = AppDimensions.xxl;
  static const double bottomBarClearance = AppDimensions.bottomBarClearance;
}
