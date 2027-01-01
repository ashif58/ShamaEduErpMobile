import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Full-width premium purple gradient Login button with pressed, loading,
/// and disabled states, white login icon, and soft purple shadow.
class LoginButton extends StatefulWidget {
  const LoginButton({
    super.key,
    required this.onPressed,
    this.label = 'Login',
    this.loadingLabel = 'Signing in...',
    this.icon = Icons.login_rounded,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final String label;
  final String loadingLabel;
  final IconData icon;
  final bool isLoading;

  @override
  State<LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<LoginButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null && !widget.isLoading;

    return GestureDetector(
      onTapDown: widget.onPressed == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapUp: widget.onPressed == null
          ? null
          : (_) => setState(() => _pressed = false),
      onTapCancel: widget.onPressed == null
          ? null
          : () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        height: 48,
        transform: Matrix4.translationValues(0, _pressed ? 1.5 : 0, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDisabled
                ? [
                    LoginPalette.primaryPurple.withValues(alpha: 0.48),
                    LoginPalette.deepPurple.withValues(alpha: 0.48),
                  ]
                : const [
                    LoginPalette.vibrantPurple,
                    LoginPalette.primaryPurple,
                    LoginPalette.deepPurple,
                  ],
            stops: isDisabled ? null : const [0.0, 0.55, 1.0],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: isDisabled
              ? null
              : [
                  BoxShadow(
                    color: LoginPalette.primaryPurple
                        .withValues(alpha: _pressed ? 0.22 : 0.36),
                    blurRadius: _pressed ? 8 : 16,
                    offset: Offset(0, _pressed ? 3 : 7),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: widget.isLoading ? null : widget.onPressed,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.isLoading) ...[
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.3,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ] else ...[
                    Icon(
                      widget.icon,
                      size: 22,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Text(
                    widget.isLoading ? widget.loadingLabel : widget.label,
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
