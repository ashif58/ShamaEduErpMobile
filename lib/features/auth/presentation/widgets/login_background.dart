import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Soft peach-to-cream-to-lavender background with subtle layered
/// decorative purple waves anchored along the bottom edge.
class LoginBackground extends StatelessWidget {
  const LoginBackground({
    super.key,
    required this.child,
    this.showBottomWaves = true,
  });

  final Widget child;
  final bool showBottomWaves;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            LoginPalette.softPeach,
            LoginPalette.bgCream,
            LoginPalette.bgBottomLavender,
          ],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: Stack(
        children: [
          if (showBottomWaves)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 68,
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _BottomWavesPainter(),
                ),
              ),
            ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _BottomWavesPainter extends CustomPainter {
  const _BottomWavesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Back translucent lavender wave
    final backPath = Path()
      ..moveTo(0, h * 0.42)
      ..cubicTo(
        w * 0.16,
        h * 0.10,
        w * 0.34,
        h * 0.50,
        w * 0.58,
        h * 0.38,
      )
      ..cubicTo(
        w * 0.78,
        h * 0.28,
        w * 0.88,
        h * 0.02,
        w,
        h * 0.12,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final backPaint = Paint()
      ..color = LoginPalette.softWaveBack.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;
    canvas.drawPath(backPath, backPaint);

    // Front vibrant purple wave
    final frontPath = Path()
      ..moveTo(0, h * 0.62)
      ..cubicTo(
        w * 0.18,
        h * 0.24,
        w * 0.40,
        h * 0.72,
        w * 0.66,
        h * 0.52,
      )
      ..cubicTo(
        w * 0.82,
        h * 0.40,
        w * 0.92,
        h * 0.24,
        w,
        h * 0.34,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final frontPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          LoginPalette.softWaveFrontStart,
          LoginPalette.softWaveFrontMid,
          LoginPalette.softWaveFrontEnd,
        ],
        stops: [0.0, 0.55, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;
    canvas.drawPath(frontPath, frontPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
