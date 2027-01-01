import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Displays "Welcome Back!" heading with deep navy/purple split color,
/// muted lavender-grey subtitle, and short purple accent underline bar.
class LoginHeader extends StatelessWidget {
  const LoginHeader({
    super.key,
    this.primaryTitle = 'Welcome ',
    this.accentTitle = 'Back!',
    this.subtitle = 'Sign in to your school account',
    this.horizontalIndent = 16,
  });

  final String primaryTitle;
  final String accentTitle;
  final String subtitle;
  final double horizontalIndent;

  @override
  Widget build(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.headlineLarge;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalIndent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: primaryTitle,
                    style: const TextStyle(color: LoginPalette.deepNavy),
                  ),
                  TextSpan(
                    text: accentTitle,
                    style: const TextStyle(color: LoginPalette.primaryPurple),
                  ),
                ],
              ),
              style: (baseStyle ?? const TextStyle()).copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                height: 1.12,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: LoginPalette.secondaryText,
              letterSpacing: -0.1,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 9),
          Container(
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: LoginPalette.primaryPurple,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }
}
