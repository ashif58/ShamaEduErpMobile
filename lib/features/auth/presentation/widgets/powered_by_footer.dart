import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Centered footer pill showing "Powered by Shama Edu ERP" flanked by
/// thin decorative purple lines on both sides.
class PoweredByFooter extends StatelessWidget {
  const PoweredByFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          flex: 2,
          child: _AccentLine(),
        ),
        const SizedBox(width: 10),
        Flexible(
          flex: 9,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: LoginPalette.pillBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bolt_rounded,
                    size: 16,
                    color: LoginPalette.boltGold,
                  ),
                  SizedBox(width: 5),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 12.5, height: 1.1),
                      children: [
                        TextSpan(
                          text: 'Powered by ',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: LoginPalette.secondaryText,
                          ),
                        ),
                        TextSpan(
                          text: 'Shama Edu ERP',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: LoginPalette.primaryPurple,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          flex: 2,
          child: _AccentLine(),
        ),
      ],
    );
  }
}

class _AccentLine extends StatelessWidget {
  const _AccentLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1.8,
      decoration: BoxDecoration(
        color: LoginPalette.dividerLine.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}
