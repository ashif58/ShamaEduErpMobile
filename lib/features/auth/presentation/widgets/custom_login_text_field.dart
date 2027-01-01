import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Custom reusable SHAMA login input field matching the reference design:
/// - Label row above with small purple icon, deep-navy bold text & red '*'
/// - Soft lavender-tinted rounded container (20px radius) with subtle shadow
/// - Separate light-purple rounded icon box on the left
/// - Optional trailing widget (e.g. valid check icon or visibility toggle)
/// - Crisp inline validation message beneath the field container
class CustomLoginTextField extends StatelessWidget {
  const CustomLoginTextField({
    super.key,
    required this.label,
    required this.labelIcon,
    required this.fieldIcon,
    required this.controller,
    required this.hintText,
    this.isRequired = true,
    this.obscureText = false,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.next,
    this.keyboardType,
    this.autofillHints,
    this.validator,
    this.onFieldSubmitted,
    this.onChanged,
    this.suffix,
    this.fieldKey,
  });

  final String label;
  final IconData labelIcon;
  final IconData fieldIcon;
  final TextEditingController controller;
  final String hintText;
  final bool isRequired;
  final bool obscureText;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: fieldKey,
      initialValue: controller.text,
      validator: (_) => validator?.call(controller.text),
      builder: (state) {
        final hasError = state.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label Row
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 5),
              child: Row(
                children: [
                  Icon(
                    labelIcon,
                    size: 16.5,
                    color: LoginPalette.deepNavy,
                  ),
                  const SizedBox(width: 6),
                  Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: LoginPalette.deepNavy,
                        letterSpacing: -0.1,
                      ),
                      children: [
                        TextSpan(text: label),
                        if (isRequired)
                          const TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: LoginPalette.requiredRed,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Custom Rounded Lavender Field Container
            _StyledFieldContainer(
              hasError: hasError,
              fieldIcon: fieldIcon,
              suffix: suffix,
              child: TextField(
                controller: controller,
                obscureText: obscureText,
                textCapitalization: textCapitalization,
                textInputAction: textInputAction,
                keyboardType: keyboardType,
                autofillHints: autofillHints,
                onSubmitted: onFieldSubmitted,
                onChanged: (value) {
                  state.didChange(value);
                  onChanged?.call(value);
                },
                cursorColor: LoginPalette.primaryPurple,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: LoginPalette.deepNavy,
                  letterSpacing: -0.1,
                ),
                decoration: InputDecoration(
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 2,
                  ),
                  hintText: hintText,
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: LoginPalette.secondaryText,
                  ),
                ),
              ),
            ),

            if (hasError && state.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 14, top: 5),
                child: Text(
                  state.errorText!,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: LoginPalette.requiredRed,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _StyledFieldContainer extends StatefulWidget {
  const _StyledFieldContainer({
    required this.hasError,
    required this.fieldIcon,
    required this.child,
    this.suffix,
  });

  final bool hasError;
  final IconData fieldIcon;
  final Widget child;
  final Widget? suffix;

  @override
  State<_StyledFieldContainer> createState() => _StyledFieldContainerState();
}

class _StyledFieldContainerState extends State<_StyledFieldContainer> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.hasError
        ? LoginPalette.requiredRed.withValues(alpha: 0.75)
        : (_isFocused
            ? LoginPalette.primaryPurple.withValues(alpha: 0.75)
            : LoginPalette.borderLavender);

    return Focus(
      onFocusChange: (focused) => setState(() => _isFocused = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        height: 45,
        padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
        decoration: BoxDecoration(
          color: _isFocused ? LoginPalette.cardWhite : LoginPalette.fieldFill,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: borderColor,
            width: _isFocused ? 1.5 : 1.25,
          ),
          boxShadow: [
            BoxShadow(
              color: _isFocused
                  ? LoginPalette.primaryPurple.withValues(alpha: 0.14)
                  : LoginPalette.primaryPurple.withValues(alpha: 0.08),
              blurRadius: _isFocused ? 10 : 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Separate light-purple icon box on the left
            Container(
              width: 40,
              height: 34,
              decoration: BoxDecoration(
                color: LoginPalette.fieldIconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                widget.fieldIcon,
                size: 19,
                color: LoginPalette.primaryPurple,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(child: widget.child),
            if (widget.suffix != null) ...[
              const SizedBox(width: 6),
              widget.suffix!,
            ],
          ],
        ),
      ),
    );
  }
}
