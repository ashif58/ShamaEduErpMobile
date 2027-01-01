import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Horizontally aligned Remember me checkbox and Forgot password? action.
class RememberMeSection extends StatelessWidget {
  const RememberMeSection({
    super.key,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.onForgotPassword,
  });

  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onRememberMeChanged(!rememberMe),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: rememberMe
                          ? LoginPalette.primaryPurple
                          : LoginPalette.cardWhite,
                      borderRadius: BorderRadius.circular(6.5),
                      border: Border.all(
                        color: rememberMe
                            ? LoginPalette.primaryPurple
                            : LoginPalette.borderLavender,
                        width: 1.6,
                      ),
                    ),
                    child: rememberMe
                        ? const Icon(
                            Icons.check_rounded,
                            size: 15,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(width: 9),
                  const Flexible(
                    child: Text(
                      'Remember me',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: LoginPalette.deepNavy,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            minimumSize: const Size(48, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          onPressed: onForgotPassword,
          child: const Text(
            'Forgot password?',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: LoginPalette.primaryPurple,
            ),
          ),
        ),
      ],
    );
  }
}
