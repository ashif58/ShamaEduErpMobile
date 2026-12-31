import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';
import 'dynamic_brand_palette.dart';
import 'tenant_theme.dart';

export 'app_colors.dart';
export 'app_dimensions.dart';
export 'app_radius.dart';
export 'app_typography.dart';
export 'dynamic_brand_palette.dart';

/// Unified SHAMA edu ERP Material 3 theme driven dynamically by backend
/// `TenantThemeConfig` (`primaryColor`, `accentColor`, `headerColor`,
/// `sidebarColor`, `fontFamily`, `fontSizePx`, `borderRadiusPx`, `darkMode`).
class AppTheme {
  const AppTheme._();

  static ThemeData light({
    TenantThemeConfig tenantTheme = TenantThemeConfig.empty,
  }) {
    final brand = DynamicBrandPalette.fromTenantTheme(
      tenantTheme,
      Brightness.light,
    );
    final primary = brand.brandStrong;
    final secondary = tenantTheme.parsedAccentColor ?? brand.brandAccent;
    final radius = (tenantTheme.borderRadiusPx ?? AppRadius.control.toInt())
        .clamp(6, 24)
        .toDouble();
    final cardRadius = (radius + 4).clamp(10, 24).toDouble();

    final onPrimary = brand.onBrandStrong;
    final onSecondary = AppColors.onColorFor(secondary);

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      brightness: Brightness.light,
      surface: AppColors.lightCard,
      onSurface: AppColors.lightText,
      onSurfaceVariant: AppColors.lightMuted,
      outline: AppColors.lightMuted,
      outlineVariant: AppColors.lightBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightBg,
      dividerColor: AppColors.lightBorder,
      extensions: [brand],
      appBarTheme: AppBarTheme(
        backgroundColor: brand.subPageHeaderBg,
        foregroundColor: brand.onSubPageHeader,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      textTheme: AppTypography.buildTextTheme(
        Brightness.light,
        fontFamily: tenantTheme.fontFamily,
        fontScale: tenantTheme.fontScale,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide:
              const BorderSide(color: AppColors.lightBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide:
              const BorderSide(color: AppColors.lightBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: brand.brandAccent,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.dangerText, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  static ThemeData dark({
    TenantThemeConfig tenantTheme = TenantThemeConfig.empty,
  }) {
    final brand = DynamicBrandPalette.fromTenantTheme(
      tenantTheme,
      Brightness.dark,
    );
    final primary = brand.brandAccent;
    final secondary = tenantTheme.parsedAccentColor ?? brand.brandStrong;
    final radius = (tenantTheme.borderRadiusPx ?? AppRadius.control.toInt())
        .clamp(6, 24)
        .toDouble();
    final cardRadius = (radius + 4).clamp(10, 24).toDouble();

    final onPrimary = AppColors.onColorFor(primary);
    final onSecondary = AppColors.onColorFor(secondary);

    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      onSecondary: onSecondary,
      brightness: Brightness.dark,
      surface: AppColors.darkCard,
      onSurface: AppColors.darkText,
      onSurfaceVariant: AppColors.darkMuted,
      outline: AppColors.darkMuted,
      outlineVariant: AppColors.darkBorder,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.darkBg,
      dividerColor: AppColors.darkBorder,
      extensions: [brand],
      appBarTheme: AppBarTheme(
        backgroundColor: brand.subPageHeaderBg,
        foregroundColor: brand.onSubPageHeader,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      textTheme: AppTypography.buildTextTheme(
        Brightness.dark,
        fontFamily: tenantTheme.fontFamily,
        fontScale: tenantTheme.fontScale,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkInput,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.darkBorder, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.darkBorder, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: brand.brandAccent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.2),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
