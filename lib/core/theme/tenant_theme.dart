import 'package:flutter/material.dart';

/// Post-login dynamic white-label theme matching `GET api/tenant/theme`
/// (`TenantThemeDto` on ShamaEduERP backend).
class TenantThemeConfig {
  const TenantThemeConfig({
    this.primaryColor,
    this.accentColor,
    this.headerColor,
    this.sidebarColor,
    this.fontFamily,
    this.fontSizePx,
    this.darkMode,
    this.borderRadiusPx,
    this.direction,
    this.logoUrl,
    this.layout,
    this.sidebarType,
    this.headerPosition,
    this.sidebarPosition,
  });

  final String? primaryColor;
  final String? accentColor;
  final String? headerColor;
  final String? sidebarColor;
  final String? fontFamily;
  final int? fontSizePx;
  final bool? darkMode;
  final int? borderRadiusPx;
  final String? direction;
  final String? logoUrl;
  final String? layout;
  final String? sidebarType;
  final String? headerPosition;
  final String? sidebarPosition;

  static const TenantThemeConfig empty = TenantThemeConfig();

  factory TenantThemeConfig.fromJson(Map<String, dynamic> json) {
    final rawTheme = _nonEmpty(json['theme'] ?? json['Theme'])?.toLowerCase();
    final hasDarkKey =
        json.containsKey('darkMode') || json.containsKey('DarkMode');
    bool? darkFlag;
    if (rawTheme == 'dark') {
      darkFlag = true;
    } else if (rawTheme == 'light') {
      darkFlag = false;
    } else if (hasDarkKey) {
      darkFlag = (json['darkMode'] ?? json['DarkMode']) == true;
    }

    return TenantThemeConfig(
      primaryColor: _nonEmpty(json['primaryColor'] ?? json['PrimaryColor']),
      accentColor: _nonEmpty(
        json['accentColor'] ??
            json['AccentColor'] ??
            json['secondaryColor'] ??
            json['SecondaryColor'],
      ),
      headerColor: _nonEmpty(json['headerColor'] ?? json['HeaderColor']),
      sidebarColor: _nonEmpty(json['sidebarColor'] ?? json['SidebarColor']),
      fontFamily: _nonEmpty(
        json['fontFamily'] ??
            json['FontFamily'] ??
            json['font'] ??
            json['Font'],
      ),
      fontSizePx: _toInt(json['fontSizePx'] ?? json['FontSizePx']),
      darkMode: darkFlag,
      borderRadiusPx: _toInt(json['borderRadiusPx'] ?? json['BorderRadiusPx']),
      direction: _nonEmpty(json['direction'] ?? json['Direction']),
      logoUrl: _nonEmpty(json['logoUrl'] ?? json['LogoUrl']),
      layout: _nonEmpty(json['layout'] ?? json['Layout']),
      sidebarType: _nonEmpty(json['sidebarType'] ?? json['SidebarType']),
      headerPosition:
          _nonEmpty(json['headerPosition'] ?? json['HeaderPosition']),
      sidebarPosition:
          _nonEmpty(json['sidebarPosition'] ?? json['SidebarPosition']),
    );
  }

  /// Merges a base config (e.g. from login response) with an override config
  /// (e.g. from `GET /tenant/theme`). Non-null override fields win, including
  /// `darkMode: false` so web switching dark → light propagates properly.
  TenantThemeConfig mergeWith(TenantThemeConfig override) {
    return TenantThemeConfig(
      primaryColor: override.primaryColor ?? primaryColor,
      accentColor: override.accentColor ?? accentColor,
      headerColor: override.headerColor ?? headerColor,
      sidebarColor: override.sidebarColor ?? sidebarColor,
      fontFamily: override.fontFamily ?? fontFamily,
      fontSizePx: override.fontSizePx ?? fontSizePx,
      darkMode: override.darkMode ?? darkMode,
      borderRadiusPx: override.borderRadiusPx ?? borderRadiusPx,
      direction: override.direction ?? direction,
      logoUrl: override.logoUrl ?? logoUrl,
      layout: override.layout ?? layout,
      sidebarType: override.sidebarType ?? sidebarType,
      headerPosition: override.headerPosition ?? headerPosition,
      sidebarPosition: override.sidebarPosition ?? sidebarPosition,
    );
  }

  /// Serializes into the exact backend payload expected by `PUT /api/tenant/theme`
  /// (`SaveTenantThemeCommand`).
  Map<String, dynamic> toBackendPayload({bool? isDark}) {
    final effectiveDark = isDark ?? (darkMode == true);
    final effectiveFont = fontFamily ?? 'DM Sans';
    final effectiveSidebarType = sidebarType ?? 'full';
    return {
      'layout': layout ?? 'vertical',
      'theme': effectiveDark ? 'dark' : 'light',
      'sidebarType': effectiveSidebarType,
      'sidebarColor': sidebarColor ?? '#1E5128',
      'headerColor': headerColor ?? '#FFFFFF',
      'primaryColor': primaryColor ?? '#A0CF1A',
      'accentColor': accentColor ?? primaryColor ?? '#1E5128',
      'direction': direction ?? 'ltr',
      'headerPosition': headerPosition ?? 'fixed',
      'sidebarPosition': sidebarPosition ?? 'fixed',
      'font': effectiveFont,
      'fontFamily': effectiveFont,
      'fontSizePx': fontSizePx ?? 14,
      'darkMode': effectiveDark,
      'borderRadiusPx': borderRadiusPx ?? 8,
      'compactSidebar':
          effectiveSidebarType == 'mini' || effectiveSidebarType == 'compact',
    };
  }

  Color? get parsedPrimaryColor => parseHexColor(primaryColor);
  Color? get parsedAccentColor => parseHexColor(accentColor);
  Color? get parsedHeaderColor => parseHexColor(headerColor);
  Color? get parsedSidebarColor => parseHexColor(sidebarColor);

  TextDirection get textDirection =>
      direction?.trim().toLowerCase() == 'rtl'
          ? TextDirection.rtl
          : TextDirection.ltr;

  double get fontScale {
    final px = fontSizePx;
    if (px == null || px <= 0) return 1.0;
    return (px / 14.0).clamp(0.85, 1.25);
  }

  static Color? parseHexColor(String? raw) {
    if (raw == null) return null;
    var cleaned = raw.trim().replaceFirst('#', '');
    if (cleaned.length == 3) {
      cleaned = cleaned.split('').map((c) => '$c$c').join();
    }
    if (cleaned.length == 6) {
      cleaned = 'FF$cleaned';
    }
    if (cleaned.length != 8) return null;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return null;
    return Color(value);
  }

  static String? _nonEmpty(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
