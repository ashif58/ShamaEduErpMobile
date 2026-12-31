import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shama_eduerp_mobile/core/theme/app_theme.dart';
import 'package:shama_eduerp_mobile/core/theme/tenant_theme.dart';

void main() {
  group('TenantThemeConfig', () {
    test('parses camelCase and PascalCase hex colors and border radius', () {
      final config = TenantThemeConfig.fromJson({
        'primaryColor': '#0F766E',
        'AccentColor': 'F59E0B',
        'darkMode': true,
        'borderRadiusPx': 16,
        'fontFamily': 'Inter',
      });

      expect(config.parsedPrimaryColor, const Color(0xFF0F766E));
      expect(config.parsedAccentColor, const Color(0xFFF59E0B));
      expect(config.darkMode, isTrue);
      expect(config.borderRadiusPx, 16);
      expect(config.fontFamily, 'Inter');
    });

    test('mergeWith lets explicit light theme override previous darkMode', () {
      const darkBase = TenantThemeConfig(
        primaryColor: '#2563EB',
        darkMode: true,
      );
      final lightOverride = TenantThemeConfig.fromJson({
        'theme': 'light',
        'darkMode': false,
      });

      final merged = darkBase.mergeWith(lightOverride);
      expect(merged.darkMode, isFalse);
      expect(merged.primaryColor, '#2563EB');
    });

    test('toBackendPayload matches SaveTenantThemeCommand shape', () {
      const config = TenantThemeConfig(
        primaryColor: '#2563EB',
        accentColor: '#0EA5E9',
        sidebarColor: '#0F172A',
        headerColor: '#FFFFFF',
        fontFamily: 'poppins',
        fontSizePx: 14,
        borderRadiusPx: 8,
      );

      final payload = config.toBackendPayload(isDark: true);
      expect(payload['theme'], 'dark');
      expect(payload['darkMode'], isTrue);
      expect(payload['primaryColor'], '#2563EB');
      expect(payload['sidebarColor'], '#0F172A');
      expect(payload['headerColor'], '#FFFFFF');
    });

    test('handles 3-digit shorthand hex and invalid values safely', () {
      expect(TenantThemeConfig.parseHexColor('#fff'), const Color(0xFFFFFFFF));
      expect(TenantThemeConfig.parseHexColor('not-a-color'), isNull);
      expect(TenantThemeConfig.parseHexColor(''), isNull);
      expect(TenantThemeConfig.parseHexColor(null), isNull);
    });
  });

  group('DynamicBrandPalette', () {
    test(
        'ignores web white headerColor and uses rich sidebarColor for mobile hero',
        () {
      const webDefault = TenantThemeConfig(
        primaryColor: '#A0CF1A',
        accentColor: '#1E5128',
        sidebarColor: '#1E5128',
        headerColor: '#FFFFFF',
      );

      final palette = DynamicBrandPalette.fromTenantTheme(
        webDefault,
        Brightness.light,
      );

      expect(palette.heroStart, const Color(0xFF1E5128));
      expect(palette.isHeroDark, isTrue);
      expect(palette.onHero, Colors.white);
      expect(
        DynamicBrandPalette.contrastRatio(
            palette.brandAccent, palette.navBarBg),
        greaterThanOrEqualTo(4.5),
      );
    });

    test(
        'maintains accessible contrast across all 8 web presets in light & dark mode',
        () {
      for (final preset in BrandThemePreset.presets) {
        final cfg = TenantThemeConfig(
          primaryColor: preset.primaryColor,
          accentColor: preset.accentColor,
          sidebarColor: preset.sidebarColor,
          headerColor: preset.headerColor,
        );

        for (final brightness in Brightness.values) {
          final palette = DynamicBrandPalette.fromTenantTheme(cfg, brightness);
          expect(
            DynamicBrandPalette.contrastRatio(
                palette.onHero, palette.heroStart),
            greaterThanOrEqualTo(4.5),
            reason: 'Header contrast failed for ${preset.id} ($brightness)',
          );
          expect(
            DynamicBrandPalette.contrastRatio(
                palette.brandAccent, palette.navBarBg),
            greaterThanOrEqualTo(4.5),
            reason:
                'Bottom nav accent contrast failed for ${preset.id} ($brightness)',
          );
          expect(
            DynamicBrandPalette.contrastRatio(
                palette.onBrandStrong, palette.brandStrong),
            greaterThanOrEqualTo(4.0),
            reason:
                'Strong pill contrast failed for ${preset.id} ($brightness)',
          );
        }
      }
    });
  });

  group('AppColors WCAG contrast helpers', () {
    test('uses dark navy foreground on bright lime and white on deep forest',
        () {
      expect(AppColors.onColorFor(AppColors.lime), AppColors.secondary);
      expect(AppColors.onColorFor(AppColors.primary), Colors.white);
    });

    test('uses white foreground on dark navy and deep indigo colors', () {
      expect(AppColors.onColorFor(AppColors.secondary), Colors.white);
      expect(AppColors.onColorFor(const Color(0xFF4F46E5)), Colors.white);
    });

    test('darkens bright accent on light surfaces for legibility', () {
      final darkened = AppColors.readableAccent(
        AppColors.lime,
        Brightness.light,
      );
      expect(
        HSLColor.fromColor(darkened).lightness,
        lessThan(HSLColor.fromColor(AppColors.lime).lightness),
      );
    });
  });
}
