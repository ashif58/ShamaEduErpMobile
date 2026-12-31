import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shama_logo_mark.dart';

class LoginHeroHeader extends StatefulWidget {
  const LoginHeroHeader({
    super.key,
    required this.badgeText,
    required this.title,
    required this.subtitle,
    this.showFeaturePills = true,
    this.artworkHeight = 72,
  });

  final String badgeText;
  final String title;
  final String subtitle;
  final bool showFeaturePills;
  final double artworkHeight;

  @override
  State<LoginHeroHeader> createState() => _LoginHeroHeaderState();
}

class _LoginHeroHeaderState extends State<LoginHeroHeader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.heroStart,
            AppColors.heroMid,
            AppColors.heroDeep,
            AppColors.heroVoid,
          ],
          stops: [0.0, 0.35, 0.70, 1.0],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Top-left ambient light sphere
          Positioned(
            top: -70,
            left: -70,
            child: IgnorePointer(
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.24),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom-right indigo aurora glow
          Positioned(
            bottom: -90,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryAccent.withValues(alpha: 0.36),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3D floating micro-spheres for depth
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _floatCtrl,
                builder: (context, _) {
                  final t = _floatCtrl.value;
                  return Stack(
                    children: [
                      Positioned(
                        top: 66 + (t * 8),
                        right: 26,
                        child: const _GlowOrb(size: 16, opacity: 0.42),
                      ),
                      Positioned(
                        top: 120 - (t * 10),
                        left: 24,
                        child: const _GlowOrb(size: 11, opacity: 0.32),
                      ),
                      Positioned(
                        bottom: 68 + (t * 6),
                        right: 48,
                        child: const _GlowOrb(size: 8, opacity: 0.28),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 50),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Glass Brand Pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(50),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.30),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const ShamaLogoMark(size: 11, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          widget.badgeText.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // 3D Levitating Glass Orb + Tree Artwork
                  AnimatedBuilder(
                    animation: _floatCtrl,
                    builder: (context, child) {
                      final eased =
                          Curves.easeInOut.transform(_floatCtrl.value);
                      final dy = -5.0 * eased;
                      final tiltX = 0.08 * math.sin(eased * math.pi);
                      final tiltY = -0.10 * (eased - 0.5);

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform(
                            alignment: Alignment.center,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0022)
                              ..rotateX(tiltX)
                              ..rotateY(tiltY)
                              ..translateByDouble(0.0, dy, 0.0, 1.0),
                            child: child,
                          ),
                          // Grounded 3D contact shadow under the floating orb
                          const SizedBox(height: 4),
                          Container(
                            width: 74 + (eased * 10),
                            height: 7,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(99),
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.primaryLight
                                      .withValues(alpha: 0.30 - (eased * 0.10)),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                    child: Container(
                      width: widget.artworkHeight + 14,
                      height: widget.artworkHeight + 14,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.18),
                            Colors.white.withValues(alpha: 0.04),
                            AppColors.primaryAccent.withValues(alpha: 0.22),
                          ],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.primaryAccent.withValues(alpha: 0.42),
                            blurRadius: 28,
                            spreadRadius: 2,
                          ),
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/shama-login-tree-transparent.png',
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const ShamaLogoMark(
                          size: 54,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 11,
                      height: 1.35,
                    ),
                  ),

                  if (widget.showFeaturePills) ...[
                    const SizedBox(height: 7),
                    const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _FeaturePill(label: 'Smart Analytics'),
                          SizedBox(width: 6),
                          _FeaturePill(label: 'Multi-School'),
                          SizedBox(width: 6),
                          _FeaturePill(label: 'Secure & Fast'),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Colors.white.withValues(alpha: opacity),
            AppColors.primaryLight.withValues(alpha: opacity * 0.4),
            Colors.transparent,
          ],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity * 0.6),
          width: 0.6,
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_rounded, size: 11, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
