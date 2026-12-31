import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Centralized dynamic typography builder.
/// Uses the backend-supplied [fontFamily] (via Google Fonts) and [fontScale]
/// so every school tenant controls its own typeface & sizing dynamically.
class AppTypography {
  const AppTypography._();

  static const String defaultFontFamily = 'DM Sans';

  static const Map<String, String> _fontAliases = {
    'inter': 'Inter',
    'poppins': 'Poppins',
    'dm sans': 'DM Sans',
    'dmsans': 'DM Sans',
    'plus jakarta sans': 'Plus Jakarta Sans',
    'roboto': 'Roboto',
    'lato': 'Lato',
    'open sans': 'Open Sans',
    'nunito': 'Nunito',
    'source sans 3': 'Source Sans 3',
    'source sans pro': 'Source Sans 3',
    'manrope': 'Manrope',
    'work sans': 'Work Sans',
  };

  /// Normalizes backend font slugs (e.g. `'poppins'`, `'dm sans'`) to the
  /// exact case-sensitive family names expected by `GoogleFonts.getFont(...)`.
  static String normalizeFontFamily(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return defaultFontFamily;
    return _fontAliases[trimmed.toLowerCase()] ?? trimmed;
  }

  /// Applies tabular lining numerals so times, counts, years, and metrics
  /// align cleanly without horizontal jitter.
  static TextStyle tabular(TextStyle? style) => (style ?? const TextStyle())
      .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  static TextStyle _font(
    String family, {
    required double fontSize,
    required FontWeight fontWeight,
    required Color color,
    double? letterSpacing,
    double? height,
  }) {
    try {
      return GoogleFonts.getFont(
        family,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    } catch (_) {
      return GoogleFonts.dmSans(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        height: height,
      );
    }
  }

  static TextTheme _baseTextTheme(String family, Brightness brightness) {
    final source = brightness == Brightness.dark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;
    try {
      return GoogleFonts.getTextTheme(family, source);
    } catch (_) {
      return GoogleFonts.dmSansTextTheme(source);
    }
  }

  static TextTheme buildTextTheme(
    Brightness brightness, {
    String? fontFamily,
    double fontScale = 1.0,
  }) {
    final isDark = brightness == Brightness.dark;
    final primaryText = isDark ? AppColors.darkText : AppColors.lightText;
    final mutedText = isDark ? AppColors.darkMuted : AppColors.lightMuted;
    final resolvedFamily = normalizeFontFamily(fontFamily);

    final base = _baseTextTheme(resolvedFamily, brightness).apply(
      bodyColor: primaryText,
      displayColor: primaryText,
    );

    return base.copyWith(
      headlineLarge: _font(
        resolvedFamily,
        fontSize: 24 * fontScale,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.2,
        color: primaryText,
      ),
      headlineMedium: _font(
        resolvedFamily,
        fontSize: 20 * fontScale,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: primaryText,
      ),
      titleLarge: _font(
        resolvedFamily,
        fontSize: 17 * fontScale,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.25,
        color: primaryText,
      ),
      titleMedium: _font(
        resolvedFamily,
        fontSize: 15 * fontScale,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        height: 1.3,
        color: primaryText,
      ),
      titleSmall: _font(
        resolvedFamily,
        fontSize: 14 * fontScale,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.3,
        color: primaryText,
      ),
      bodyMedium: _font(
        resolvedFamily,
        fontSize: 13.5 * fontScale,
        fontWeight: FontWeight.w400,
        color: primaryText,
        height: 1.4,
      ),
      bodySmall: _font(
        resolvedFamily,
        fontSize: 12 * fontScale,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.05,
        color: mutedText,
        height: 1.4,
      ),
      labelLarge: _font(
        resolvedFamily,
        fontSize: 13 * fontScale,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        height: 1.2,
        color: primaryText,
      ),
      labelMedium: _font(
        resolvedFamily,
        fontSize: 12 * fontScale,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        height: 1.2,
        color: primaryText,
      ),
      labelSmall: _font(
        resolvedFamily,
        fontSize: 11 * fontScale,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.15,
        height: 1.2,
        color: mutedText,
      ),
    );
  }

  static TextStyle metric(BuildContext context, {Color? color}) {
    final base = Theme.of(context).textTheme.titleLarge;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return tabular(
      (base ?? const TextStyle()).copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: color ?? (isDark ? AppColors.darkText : AppColors.lightText),
      ),
    );
  }
}
