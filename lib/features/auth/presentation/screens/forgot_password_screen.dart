import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../widgets/classroom_illustration.dart';
import '../widgets/custom_login_text_field.dart';
import '../widgets/login_background.dart';
import '../widgets/login_button.dart';
import '../widgets/login_card.dart';
import '../widgets/login_header.dart';
import '../widgets/powered_by_footer.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _schoolCodeCtrl = TextEditingController();
  final _identifierCtrl = TextEditingController();

  bool _isLoading = false;
  bool _otpSent = false;
  bool _hasSchoolCode = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _schoolCodeCtrl.addListener(_onSchoolCodeChanged);
  }

  void _onSchoolCodeChanged() {
    final hasValue = _schoolCodeCtrl.text.trim().isNotEmpty;
    if (hasValue != _hasSchoolCode && mounted) {
      setState(() => _hasSchoolCode = hasValue);
    }
  }

  @override
  void dispose() {
    _schoolCodeCtrl.removeListener(_onSchoolCodeChanged);
    _schoolCodeCtrl.dispose();
    _identifierCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref.read(authRepositoryProvider).requestPasswordResetOtp(
            schoolCode: _schoolCodeCtrl.text,
            userIdentifier: _identifierCtrl.text,
          );
      if (mounted) {
        setState(() {
          _isLoading = false;
          _otpSent = true;
        });
      }
    } on ApiException catch (err) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = err.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = 'Unable to send OTP. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final compact = screenHeight < 700;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: LoginPalette.softPeach,
        resizeToAvoidBottomInset: true,
        body: LoginBackground(
          showBottomWaves: !keyboardOpen,
          child: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        // Classroom illustration with floating back button
                        Stack(
                          children: [
                            ClassroomIllustration(
                              maxHeight: keyboardOpen
                                  ? 120
                                  : (compact ? screenHeight * 0.28 : null),
                            ),
                            SafeArea(
                              bottom: false,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 12,
                                  top: 8,
                                ),
                                child: Material(
                                  color: LoginPalette.cardWhite
                                      .withValues(alpha: 0.90),
                                  borderRadius: BorderRadius.circular(14),
                                  elevation: 2,
                                  shadowColor: LoginPalette.primaryPurple
                                      .withValues(alpha: 0.20),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () => context.pop(),
                                    child: const SizedBox(
                                      width: 40,
                                      height: 40,
                                      child: Icon(
                                        Icons.arrow_back_rounded,
                                        size: 20,
                                        color: LoginPalette.deepNavy,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Main rounded card matching LoginScreen
                        Transform.translate(
                          offset: const Offset(0, -6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: LoginCard(
                              padding: EdgeInsets.fromLTRB(
                                18,
                                compact ? 16 : 20,
                                18,
                                compact ? 14 : 18,
                              ),
                              child: Form(
                                key: _formKey,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    const LoginHeader(
                                      primaryTitle: 'Forgot ',
                                      accentTitle: 'Password?',
                                      subtitle:
                                          'Enter your details to receive a 6-digit OTP',
                                    ),
                                    SizedBox(height: compact ? 12 : 16),

                                    if (_otpSent) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFECFDF5),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          border: Border.all(
                                            color: const Color(0xFF6EE7B7),
                                            width: 1.2,
                                          ),
                                        ),
                                        child: const Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.check_circle_rounded,
                                              color: Color(0xFF059669),
                                              size: 19,
                                            ),
                                            SizedBox(width: 9),
                                            Expanded(
                                              child: Text(
                                                'OTP sent! Please check your registered email or mobile number.',
                                                style: TextStyle(
                                                  color: Color(0xFF065F46),
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w600,
                                                  height: 1.3,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: compact ? 10 : 14),
                                    ],

                                    // School Code
                                    CustomLoginTextField(
                                      label: 'School Code',
                                      labelIcon: Icons.apartment_rounded,
                                      fieldIcon: Icons.business_rounded,
                                      controller: _schoolCodeCtrl,
                                      hintText: 'e.g. SHAMA001',
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.organizationName,
                                      ],
                                      suffix: _hasSchoolCode
                                          ? const Icon(
                                              Icons
                                                  .check_circle_outline_rounded,
                                              size: 20,
                                              color: LoginPalette.validGreen,
                                            )
                                          : null,
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'School code is required.';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: compact ? 10 : 12),

                                    // Username or Email
                                    CustomLoginTextField(
                                      label: 'Username or Email',
                                      labelIcon: Icons.person_outline_rounded,
                                      fieldIcon: Icons.person_outline_rounded,
                                      controller: _identifierCtrl,
                                      hintText: 'Enter your username or email',
                                      textInputAction: TextInputAction.done,
                                      keyboardType: TextInputType.emailAddress,
                                      autofillHints: const [
                                        AutofillHints.username,
                                      ],
                                      onFieldSubmitted: (_) => _sendOtp(),
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Username or email is required.';
                                        }
                                        return null;
                                      },
                                    ),

                                    if (_error != null) ...[
                                      const SizedBox(height: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF2F2),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: LoginPalette.requiredRed
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.error_outline_rounded,
                                              size: 18,
                                              color: LoginPalette.requiredRed,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _error!,
                                                style: const TextStyle(
                                                  color:
                                                      LoginPalette.requiredRed,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],

                                    SizedBox(height: compact ? 14 : 18),

                                    // Send OTP Button
                                    LoginButton(
                                      label: 'Send OTP',
                                      loadingLabel: 'Sending OTP...',
                                      icon: Icons.arrow_forward_rounded,
                                      isLoading: _isLoading,
                                      onPressed: _isLoading ? null : _sendOtp,
                                    ),
                                    const SizedBox(height: 10),

                                    // Back to Login
                                    Center(
                                      child: TextButton.icon(
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          minimumSize: const Size(48, 36),
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () => context.pop(),
                                        icon: const Icon(
                                          Icons.arrow_back_rounded,
                                          size: 17,
                                          color: LoginPalette.primaryPurple,
                                        ),
                                        label: const Text(
                                          'Back to Login',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: LoginPalette.primaryPurple,
                                          ),
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: compact ? 10 : 14),

                                    // Branded Footer Pill
                                    const PoweredByFooter(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Bottom clearance so card never collides with wave art
                        SizedBox(height: keyboardOpen ? 16 : 72),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
