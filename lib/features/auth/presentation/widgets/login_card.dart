import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Premium white/cream login card with large rounded corners, subtle lavender
/// border, diffused shadow, and translucent lavender top wave decoration.
class LoginCard extends StatelessWidget {
  const LoginCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(18, 22, 18, 20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(30));

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: LoginPalette.cardBorder,
          width: 1.5,
        ),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            LoginPalette.cardWhite,
            LoginPalette.cardTint,
            LoginPalette.cardWhite,
          ],
          stops: [0.0, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
            color: LoginPalette.primaryPurple.withValues(alpha: 0.14),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: LoginPalette.deepPurple.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(28.5)),
        child: Stack(
          children: [
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 44,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _CardTopWavePainter(),
                ),
              ),
            ),
            Padding(
              padding: padding,
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTopWavePainter extends CustomPainter {
  const _CardTopWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Upper translucent lavender swoosh mirroring reference card top
    final wavePath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.90)
      ..cubicTo(
        w * 0.80,
        h * 0.85,
        w * 0.62,
        h * 0.14,
        w * 0.38,
        h * 0.30,
      )
      ..cubicTo(
        w * 0.20,
        h * 0.42,
        w * 0.08,
        h * 0.18,
        0,
        h * 0.24,
      )
      ..close();

    final wavePaint = Paint()
      ..color = LoginPalette.cardTopWave.withValues(alpha: 0.34)
      ..style = PaintingStyle.fill;
    canvas.drawPath(wavePath, wavePaint);

    // Softer secondary highlight near the top-left corner
    final innerPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.64, 0)
      ..cubicTo(
        w * 0.46,
        h * 0.44,
        w * 0.20,
        h * 0.10,
        0,
        h * 0.34,
      )
      ..close();

    final innerPaint = Paint()
      ..color = LoginPalette.lightLavender.withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;
    canvas.drawPath(innerPath, innerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
