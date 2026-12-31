import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'tenant_theme.dart';

/// Preset brand theme mirrored from the Angular web app
/// (`ShamaEduERPFrontend/.../core/utils/theme-color.util.ts` `THEME_PRESETS`).
class BrandThemePreset {
  const BrandThemePreset({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.primaryColor,
    required this.accentColor,
    required this.sidebarColor,
    required this.headerColor,
  });

  final String id;
  final String name;
  final String subtitle;
  final String primaryColor;
  final String accentColor;
  final String sidebarColor;
  final String headerColor;

  Color get parsedPrimary =>
      TenantThemeConfig.parseHexColor(primaryColor) ?? AppColors.primary;
  Color get parsedAccent =>
      TenantThemeConfig.parseHexColor(accentColor) ?? AppColors.primary;
  Color get parsedSidebar =>
      TenantThemeConfig.parseHexColor(sidebarColor) ?? AppColors.primary;
  Color get parsedHeader =>
      TenantThemeConfig.parseHexColor(headerColor) ?? Colors.white;

  bool matches(TenantThemeConfig config) {
    final p = (config.primaryColor ?? '').trim().toUpperCase();
    final s = (config.sidebarColor ?? '').trim().toUpperCase();
    final a = (config.accentColor ?? '').trim().toUpperCase();
    if (p.isEmpty && s.isEmpty && a.isEmpty) {
      return id == 'shama-forest';
    }
    return p == primaryColor.toUpperCase() &&
        (s.isEmpty || s == sidebarColor.toUpperCase());
  }

  static const List<BrandThemePreset> presets = [
    BrandThemePreset(
      id: 'shama-forest',
      name: 'Shama Forest',
      subtitle: 'Default brand',
      primaryColor: '#A0CF1A',
      accentColor: '#1E5128',
      sidebarColor: '#1E5128',
      headerColor: '#FFFFFF',
    ),
    BrandThemePreset(
      id: 'emerald-classic',
      name: 'Emerald Classic',
      subtitle: 'Academic green',
      primaryColor: '#059669',
      accentColor: '#10B981',
      sidebarColor: '#064E3B',
      headerColor: '#FFFFFF',
    ),
    BrandThemePreset(
      id: 'royal-navy',
      name: 'Royal Navy',
      subtitle: 'Enterprise blue',
      primaryColor: '#2563EB',
      accentColor: '#0EA5E9',
      sidebarColor: '#0F172A',
      headerColor: '#FFFFFF',
    ),
    BrandThemePreset(
      id: 'indigo-slate',
      name: 'Indigo Slate',
      subtitle: 'Modern campus',
      primaryColor: '#4F46E5',
      accentColor: '#818CF8',
      sidebarColor: '#1E1B4B',
      headerColor: '#FFFFFF',
    ),
    BrandThemePreset(
      id: 'crimson-heritage',
      name: 'Crimson',
      subtitle: 'Classic maroon',
      primaryColor: '#B91C1C',
      accentColor: '#D97706',
      sidebarColor: '#450A0A',
      headerColor: '#FFFFFF',
    ),
    BrandThemePreset(
      id: 'ocean-teal',
      name: 'Ocean Teal',
      subtitle: 'Clean & calm',
      primaryColor: '#0D9488',
      accentColor: '#06B6D4',
      sidebarColor: '#134E4A',
      headerColor: '#FFFFFF',
    ),
    BrandThemePreset(
      id: 'warm-amber',
      name: 'Warm Amber',
      subtitle: 'Friendly warmth',
      primaryColor: '#D97706',
      accentColor: '#F59E0B',
      sidebarColor: '#292524',
      headerColor: '#FFFFFF',
    ),
    BrandThemePreset(
      id: 'monochrome-clean',
      name: 'Monochrome',
      subtitle: 'Minimalist slate',
      primaryColor: '#18181B',
      accentColor: '#52525B',
      sidebarColor: '#18181B',
      headerColor: '#FFFFFF',
    ),
  ];
}

/// Semantic mobile theme tokens derived dynamically from `TenantThemeConfig`
/// so web themes (where `headerColor` is typically `#FFFFFF` for desktop) always
/// produce a cohesive branded curved Home header, crisp sub-page app bars,
/// vivid bottom navigation highlights, and accessible contrast in light & dark mode.
@immutable
class DynamicBrandPalette extends ThemeExtension<DynamicBrandPalette> {
  const DynamicBrandPalette({
    required this.heroStart,
    required this.heroEnd,
    required this.onHero,
    required this.brandStrong,
    required this.onBrandStrong,
    required this.brandAccent,
    required this.brandSoftBg,
    required this.brandBorder,
    required this.subPageHeaderBg,
    required this.onSubPageHeader,
    required this.avatarBg,
    required this.onAvatar,
    required this.navBarBg,
    required this.isHeroDark,
  });

  /// Top gradient start for the Home curved brand header.
  final Color heroStart;

  /// Bottom gradient end for the Home curved brand header.
  final Color heroEnd;

  /// Accessible text/icon foreground on top of the curved Home header.
  final Color onHero;

  /// Deep saturated brand fill for solid active pills (e.g. role switcher) & CTA buttons.
  final Color brandStrong;

  /// Accessible text/icon foreground on top of [brandStrong].
  final Color onBrandStrong;

  /// Vivid WCAG-readable brand accent for active bottom nav icon/label & highlights.
  final Color brandAccent;

  /// Soft translucent background for active nav pill, badges, and subtle chips.
  final Color brandSoftBg;

  /// Subtle border color matching [brandAccent].
  final Color brandBorder;

  /// Clean surface background for sub-page app bars (e.g. Attendance, Students, Fees).
  final Color subPageHeaderBg;

  /// Accessible text/icon foreground on [subPageHeaderBg].
  final Color onSubPageHeader;

  /// Avatar circle background color in headers.
  final Color avatarBg;

  /// Accessible initials color inside the avatar circle.
  final Color onAvatar;

  /// Bottom navigation bar background surface.
  final Color navBarBg;

  /// Whether [heroStart] is perceptually dark (used for status bar icon brightness).
  final bool isHeroDark;

  static DynamicBrandPalette fromTenantTheme(
    TenantThemeConfig config,
    Brightness brightness,
  ) {
    final isDark = brightness == Brightness.dark;
    final primary = config.parsedPrimaryColor ?? AppColors.primary;
    final accent = config.parsedAccentColor;
    final sidebar = config.parsedSidebarColor;
    final header = config.parsedHeaderColor;

    // Pick a rich structural brand color for the mobile curved Home header.
    // On the web, `headerColor` is typically `#FFFFFF` for the wide desktop bar,
    // so we ignore light/white `headerColor` and prefer `sidebarColor` -> `accentColor` -> `primaryColor`.
    final Color rawStrong = _pickStrongBrandColor(
      header: header,
      sidebar: sidebar,
      accent: accent,
      primary: primary,
    );

    final Color brandStrong = isDark
        ? _ensureReadableOnDark(primary, fallback: rawStrong)
        : rawStrong;

    // Keep solid pills deep/saturated in light mode, vivid in dark mode.
    final Color pillStrong = isDark
        ? _blend(rawStrong, _vividColor(primary, rawStrong), 0.35)
        : rawStrong;

    final Color heroStart = isDark
        ? _blend(AppColors.darkBg, rawStrong, 0.38)
        : rawStrong;
    final Color heroEnd = isDark
        ? _blend(AppColors.darkBg, rawStrong, 0.18)
        : _darken(rawStrong, 0.22);

    final bool isHeroDark =
        ThemeData.estimateBrightnessForColor(heroStart) == Brightness.dark;
    final Color onHero = isHeroDark ? Colors.white : AppColors.secondary;

    final Color subPageBg = isDark ? AppColors.darkBg : AppColors.lightBg;
    final Color navBg = isDark ? AppColors.darkCard : AppColors.lightCard;

    // Bottom nav / highlight accent: ensure crisp WCAG AA contrast against navBarBg.
    final Color rawAccent = _pickVividAccent(primary: primary, strong: rawStrong);
    final Color brandAccent = isDark
        ? _ensureAccessibleText(rawAccent, navBg, minRatio: 4.5)
        : _ensureAccessibleText(
            _isBrightLimeOrYellow(primary) ? rawStrong : rawAccent,
            navBg,
            minRatio: 4.5,
          );

    final Color brandSoftBg =
        brandAccent.withValues(alpha: isDark ? 0.18 : 0.11);
    final Color brandBorder =
        brandAccent.withValues(alpha: isDark ? 0.45 : 0.32);

    // Avatar badge: vivid brand circle with crisp white or dark text.
    final Color avatarBase = isDark
        ? _ensureReadableOnDark(rawAccent, fallback: rawStrong)
        : _lighten(rawStrong, 0.12);

    return DynamicBrandPalette(
      heroStart: heroStart,
      heroEnd: heroEnd,
      onHero: onHero,
      brandStrong: isDark ? pillStrong : brandStrong,
      onBrandStrong: _contrastOn(isDark ? pillStrong : brandStrong),
      brandAccent: brandAccent,
      brandSoftBg: brandSoftBg,
      brandBorder: brandBorder,
      subPageHeaderBg: subPageBg,
      onSubPageHeader: isDark ? AppColors.darkText : AppColors.lightText,
      avatarBg: avatarBase,
      onAvatar: _contrastOn(avatarBase),
      navBarBg: navBg,
      isHeroDark: isHeroDark,
    );
  }

  static Color _pickStrongBrandColor({
    required Color? header,
    required Color? sidebar,
    required Color? accent,
    required Color primary,
  }) {
    if (header != null && !_isNeutralLight(header)) {
      return header;
    }
    if (sidebar != null && !_isNeutralLight(sidebar)) {
      return sidebar;
    }
    if (accent != null && !_isNeutralLight(accent)) {
      return accent;
    }
    if (!_isNeutralLight(primary) && !_isBrightLimeOrYellow(primary)) {
      return primary;
    }
    return _darken(primary, 0.42);
  }

  static Color _pickVividAccent({
    required Color primary,
    required Color strong,
  }) {
    if (_isNeutralVeryDark(primary) && !_isNeutralVeryDark(strong)) {
      return strong;
    }
    return primary;
  }

  static Color _vividColor(Color primary, Color fallback) {
    final hsl = HSLColor.fromColor(primary);
    if (hsl.saturation < 0.12) return fallback;
    return primary;
  }

  static bool _isNeutralLight(Color c) => relativeLuminance(c) > 0.62;

  static bool _isNeutralVeryDark(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.lightness < 0.14 && hsl.saturation < 0.15;
  }

  static bool _isBrightLimeOrYellow(Color c) => relativeLuminance(c) > 0.45;

  static Color _contrastOn(Color bg) =>
      relativeLuminance(bg) > 0.48 ? AppColors.secondary : Colors.white;

  static Color _ensureReadableOnDark(Color color, {required Color fallback}) {
    if (contrastRatio(color, AppColors.darkCard) >= 3.2) return color;
    final hsl = HSLColor.fromColor(fallback);
    return hsl.withLightness(hsl.lightness.clamp(0.42, 0.60)).toColor();
  }

  static Color _ensureAccessibleText(
    Color color,
    Color surface, {
    double minRatio = 4.5,
  }) {
    if (contrastRatio(color, surface) >= minRatio) return color;
    final shouldLighten = relativeLuminance(surface) < 0.3;
    var candidate = color;
    for (var step = 0.08; step <= 0.88; step += 0.08) {
      candidate =
          shouldLighten ? _lighten(color, step) : _darken(color, step);
      if (contrastRatio(candidate, surface) >= minRatio) {
        return candidate;
      }
    }
    return shouldLighten ? Colors.white : AppColors.secondary;
  }

  static double relativeLuminance(Color c) {
    double toLinear(double channel) => channel <= 0.03928
        ? channel / 12.92
        : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * toLinear(c.r) +
        0.7152 * toLinear(c.g) +
        0.0722 * toLinear(c.b);
  }

  static double contrastRatio(Color fg, Color bg) {
    final l1 = relativeLuminance(fg);
    final l2 = relativeLuminance(bg);
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  static Color _darken(Color color, double factor) {
    final f = 1 - factor.clamp(0.0, 1.0);
    return Color.from(
      alpha: color.a,
      red: (color.r * f).clamp(0.0, 1.0),
      green: (color.g * f).clamp(0.0, 1.0),
      blue: (color.b * f).clamp(0.0, 1.0),
    );
  }

  static Color _lighten(Color color, double factor) {
    final f = factor.clamp(0.0, 1.0);
    return Color.from(
      alpha: color.a,
      red: (color.r + (1 - color.r) * f).clamp(0.0, 1.0),
      green: (color.g + (1 - color.g) * f).clamp(0.0, 1.0),
      blue: (color.b + (1 - color.b) * f).clamp(0.0, 1.0),
    );
  }

  static Color _blend(Color base, Color overlay, double t) =>
      Color.lerp(base, overlay, t.clamp(0.0, 1.0)) ?? base;

  @override
  DynamicBrandPalette copyWith({
    Color? heroStart,
    Color? heroEnd,
    Color? onHero,
    Color? brandStrong,
    Color? onBrandStrong,
    Color? brandAccent,
    Color? brandSoftBg,
    Color? brandBorder,
    Color? subPageHeaderBg,
    Color? onSubPageHeader,
    Color? avatarBg,
    Color? onAvatar,
    Color? navBarBg,
    bool? isHeroDark,
  }) {
    return DynamicBrandPalette(
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
      onHero: onHero ?? this.onHero,
      brandStrong: brandStrong ?? this.brandStrong,
      onBrandStrong: onBrandStrong ?? this.onBrandStrong,
      brandAccent: brandAccent ?? this.brandAccent,
      brandSoftBg: brandSoftBg ?? this.brandSoftBg,
      brandBorder: brandBorder ?? this.brandBorder,
      subPageHeaderBg: subPageHeaderBg ?? this.subPageHeaderBg,
      onSubPageHeader: onSubPageHeader ?? this.onSubPageHeader,
      avatarBg: avatarBg ?? this.avatarBg,
      onAvatar: onAvatar ?? this.onAvatar,
      navBarBg: navBarBg ?? this.navBarBg,
      isHeroDark: isHeroDark ?? this.isHeroDark,
    );
  }

  @override
  DynamicBrandPalette lerp(
    ThemeExtension<DynamicBrandPalette>? other,
    double t,
  ) {
    if (other is! DynamicBrandPalette) return this;
    return DynamicBrandPalette(
      heroStart: Color.lerp(heroStart, other.heroStart, t) ?? heroStart,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t) ?? heroEnd,
      onHero: Color.lerp(onHero, other.onHero, t) ?? onHero,
      brandStrong:
          Color.lerp(brandStrong, other.brandStrong, t) ?? brandStrong,
      onBrandStrong:
          Color.lerp(onBrandStrong, other.onBrandStrong, t) ?? onBrandStrong,
      brandAccent:
          Color.lerp(brandAccent, other.brandAccent, t) ?? brandAccent,
      brandSoftBg:
          Color.lerp(brandSoftBg, other.brandSoftBg, t) ?? brandSoftBg,
      brandBorder:
          Color.lerp(brandBorder, other.brandBorder, t) ?? brandBorder,
      subPageHeaderBg: Color.lerp(subPageHeaderBg, other.subPageHeaderBg, t) ??
          subPageHeaderBg,
      onSubPageHeader: Color.lerp(onSubPageHeader, other.onSubPageHeader, t) ??
          onSubPageHeader,
      avatarBg: Color.lerp(avatarBg, other.avatarBg, t) ?? avatarBg,
      onAvatar: Color.lerp(onAvatar, other.onAvatar, t) ?? onAvatar,
      navBarBg: Color.lerp(navBarBg, other.navBarBg, t) ?? navBarBg,
      isHeroDark: t < 0.5 ? isHeroDark : other.isHeroDark,
    );
  }
}

extension DynamicBrandBuildContext on BuildContext {
  /// Returns the active [DynamicBrandPalette] derived from the web tenant theme.
  DynamicBrandPalette get brand {
    final ext = Theme.of(this).extension<DynamicBrandPalette>();
    if (ext != null) return ext;
    return DynamicBrandPalette.fromTenantTheme(
      TenantThemeConfig.empty,
      Theme.of(this).brightness,
    );
  }
}
