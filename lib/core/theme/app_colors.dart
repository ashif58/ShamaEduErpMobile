import 'package:flutter/material.dart';

/// Centralized SHAMA edu ERP color palette aligned with the web application
/// and mobile reference design.
class AppColors {
  const AppColors._();

  // Primary Brand — Forest Green & Lime Accent
  static const Color primary = Color(0xFF15552D);
  static const Color primaryDark = Color(0xFF104522);
  static const Color primaryDeep = Color(0xFF0C361A);
  static const Color primaryLight = Color(0xFF227A43);
  static const Color primarySoft = Color(0xFFE7F2EB);

  static const Color lime = Color(0xFFA4D313);
  static const Color limeDark = Color(0xFF8BB60B);
  static const Color limeSoft = Color(0xFFF1F9D8);

  // Backwards-compatible brand aliases used by existing widgets
  static const Color primaryAccent = Color(0xFF1E6E3B);
  static const Color secondary = Color(0xFF172033);

  // Deep Hero Surfaces (Login & Header)
  static const Color heroStart = Color(0xFF15552D);
  static const Color heroMid = Color(0xFF104522);
  static const Color heroDeep = Color(0xFF0C361A);
  static const Color heroVoid = Color(0xFF082412);

  // Light Surfaces
  static const Color lightBg = Color(0xFFF7F9F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightText = Color(0xFF172033);
  static const Color lightMuted = Color(0xFF64748B);

  // Neutral Deep Slate Dark Surfaces (harmonizes with any dynamic web theme)
  static const Color darkBg = Color(0xFF0B1220);
  static const Color darkCard = Color(0xFF131C2E);
  static const Color darkInput = Color(0xFF1A2538);
  static const Color darkBorder = Color(0xFF223047);
  static const Color darkText = Color(0xFFF1F5F9);
  static const Color darkMuted = Color(0xFF94A3B8);

  // Semantic Colors
  static const Color success = Color(0xFF16A36A);
  static const Color successText = Color(0xFF128053);
  static const Color successBg = Color(0xFFEAF7F1);

  static const Color warning = Color(0xFFE99A16);
  static const Color warningText = Color(0xFFB4690E);
  static const Color warningBg = Color(0xFFFFF6E5);

  static const Color danger = Color(0xFFE5485B);
  static const Color dangerText = Color(0xFFC8283B);
  static const Color dangerBg = Color(0xFFFDEDEF);

  static const Color info = Color(0xFF299BCB);
  static const Color infoText = Color(0xFF1A78A1);
  static const Color infoBg = Color(0xFFEAF5FA);

  static const Color purple = Color(0xFF6552E8);
  static const Color purpleBg = Color(0xFFF1EFFD);

  static const Color peachBg = Color(0xFFFEF3EA);
  static const Color peachText = Color(0xFFC25B12);

  static const Color iceBg = Color(0xFFF1F5FB);
  static const Color iceText = Color(0xFF475569);

  /// Returns an accessible high-contrast foreground color (dark navy or white)
  /// for text/icons rendered on top of a dynamic tenant [background] color.
  static Color onColorFor(Color background) {
    final brightness = ThemeData.estimateBrightnessForColor(background);
    return brightness == Brightness.light ? secondary : Colors.white;
  }

  /// Ensures a brand [color] used as text or icon on a light/dark surface
  /// maintains legible contrast.
  static Color readableAccent(Color color, Brightness surfaceBrightness) {
    if (surfaceBrightness == Brightness.dark) {
      if (ThemeData.estimateBrightnessForColor(color) == Brightness.dark) {
        return lime;
      }
      return color;
    }
    if (ThemeData.estimateBrightnessForColor(color) == Brightness.light) {
      final hsl = HSLColor.fromColor(color);
      return hsl
          .withLightness((hsl.lightness - 0.28).clamp(0.18, 0.38))
          .toColor();
    }
    return color;
  }
}

/// Centralized design tokens for the SHAMA Edu ERP mobile login screen.
class LoginPalette {
  const LoginPalette._();

  // Brand purples
  static const Color primaryPurple = Color(0xFF7615D1);
  static const Color deepPurple = Color(0xFF5410A8);
  static const Color vibrantPurple = Color(0xFF8322E0);
  static const Color softWaveBack = Color(0xFFD8B8FA);
  static const Color softWaveFrontStart = Color(0xFF9F4AF2);
  static const Color softWaveFrontMid = Color(0xFF7E22CE);
  static const Color softWaveFrontEnd = Color(0xFFB36DF8);

  // Lavender tints
  static const Color lightLavender = Color(0xFFF3E9FF);
  static const Color fieldFill = Color(0xFFFAF5FF);
  static const Color fieldIconBg = Color(0xFFEDE0FC);
  static const Color borderLavender = Color(0xFFD7B9F5);
  static const Color cardBorder = Color(0xFFE3CCF9);
  static const Color cardTopWave = Color(0xFFD7B9F5);
  static const Color pillBg = Color(0xFFF3ECFC);
  static const Color dividerLine = Color(0xFFA06CE0);

  // Background & surfaces
  static const Color softPeach = Color(0xFFFFF0E6);
  static const Color bgCream = Color(0xFFFDF3F2);
  static const Color bgBottomLavender = Color(0xFFF6EEFF);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color cardTint = Color(0xFFFDF9FF);

  // Typography & semantic
  static const Color deepNavy = Color(0xFF171A50);
  static const Color secondaryText = Color(0xFF77718F);
  static const Color requiredRed = Color(0xFFE11D48);
  static const Color validGreen = Color(0xFF22A06B);
  static const Color boltGold = Color(0xFFF5A623);
  static const Color errorBannerBg = Color(0xFF991B1B);
}
