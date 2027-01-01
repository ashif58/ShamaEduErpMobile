import 'package:flutter/material.dart';

/// Displays the SHAMA Edu ERP classroom illustration preserving its exact
/// original aspect ratio (850 x 610) across screen sizes.
class ClassroomIllustration extends StatelessWidget {
  const ClassroomIllustration({
    super.key,
    this.maxHeight,
  });

  /// Original cropped asset aspect ratio (width / height).
  static const double aspectRatio = 850 / 610;

  /// Optional height cap for compact screens or open keyboard states.
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: maxHeight ?? double.infinity,
        ),
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: Image.asset(
            'assets/images/classroom_illustration.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => const SizedBox(height: 160),
          ),
        ),
      ),
    );
  }
}
