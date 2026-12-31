import 'package:flutter/material.dart';

/// Official Shama Education ERP stacked-layers brand logo icon.
/// Matches login.component.html SVG path exactly.
class ShamaLogoMark extends StatelessWidget {
  const ShamaLogoMark({
    super.key,
    this.size = 30,
    this.color = const Color(0xFF4F46E5),
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _ShamaLogoPainter(color),
    );
  }
}

class _ShamaLogoPainter extends CustomPainter {
  _ShamaLogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24;
    final sy = size.height / 24;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * ((sx + sy) / 2)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final top = Path()
      ..moveTo(12 * sx, 2 * sy)
      ..lineTo(2 * sx, 7 * sy)
      ..lineTo(12 * sx, 12 * sy)
      ..lineTo(22 * sx, 7 * sy)
      ..close();

    final mid = Path()
      ..moveTo(2 * sx, 12 * sy)
      ..lineTo(12 * sx, 17 * sy)
      ..lineTo(22 * sx, 12 * sy);

    final bottom = Path()
      ..moveTo(2 * sx, 17 * sy)
      ..lineTo(12 * sx, 22 * sy)
      ..lineTo(22 * sx, 17 * sy);

    canvas
      ..drawPath(top, paint)
      ..drawPath(mid, paint)
      ..drawPath(bottom, paint);
  }

  @override
  bool shouldRepaint(covariant _ShamaLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
