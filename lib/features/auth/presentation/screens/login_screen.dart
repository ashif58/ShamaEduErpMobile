import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../widgets/classroom_illustration.dart';
import '../widgets/custom_login_text_field.dart';
import '../widgets/login_background.dart';
import '../widgets/login_button.dart';
import '../widgets/login_card.dart';
import '../widgets/login_header.dart';
import '../widgets/powered_by_footer.dart';
import '../widgets/remember_me_section.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _schoolCodeCtrl = TextEditingController();
  final _userIdCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _hasSchoolCode = false;

  @override
  void initState() {
    super.initState();
    _schoolCodeCtrl.addListener(_onSchoolCodeChanged);
    _loadRemembered();
  }

  void _onSchoolCodeChanged() {
    final hasValue = _schoolCodeCtrl.text.trim().isNotEmpty;
    if (hasValue != _hasSchoolCode && mounted) {
      setState(() => _hasSchoolCode = hasValue);
    }
  }

  Future<void> _loadRemembered() async {
    final saved = await ref.read(authRepositoryProvider).loadRememberedLogin();
    if (!mounted) return;
    if (saved.schoolCode.isNotEmpty) {
      _schoolCodeCtrl.text = saved.schoolCode;
    }
    if (saved.userId.isNotEmpty) {
      _userIdCtrl.text = saved.userId;
    }
    setState(() {
      _rememberMe = saved.rememberMe;
      _hasSchoolCode = _schoolCodeCtrl.text.trim().isNotEmpty;
    });
  }

  @override
  void dispose() {
    _schoolCodeCtrl.removeListener(_onSchoolCodeChanged);
    _schoolCodeCtrl.dispose();
    _userIdCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    ref.read(authControllerProvider.notifier).clearError();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final ok = await ref.read(authControllerProvider.notifier).login(
          schoolCode: _schoolCodeCtrl.text,
          userId: _userIdCtrl.text,
          password: _passwordCtrl.text,
          rememberMe: _rememberMe,
        );

    if (!mounted) return;
    if (ok) {
      context.go('/dashboard');
    } else {
      final msg = ref.read(authControllerProvider).errorMessage;
      if (msg != null && msg.isNotEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              backgroundColor: LoginPalette.errorBannerBg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              content: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      msg,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      authControllerProvider.select((s) => s.isLoading),
    );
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
                        // Classroom illustration preserving reference proportions
                        ClassroomIllustration(
                          maxHeight: keyboardOpen
                              ? 120
                              : (compact ? screenHeight * 0.28 : null),
                        ),

                        // Main login card overlapping bottom edge of illustration slightly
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
                                    const LoginHeader(),
                                    SizedBox(height: compact ? 10 : 14),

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
                                    SizedBox(height: compact ? 8 : 11),

                                    // Username
                                    CustomLoginTextField(
                                      label: 'Username',
                                      labelIcon: Icons.person_outline_rounded,
                                      fieldIcon: Icons.person_outline_rounded,
                                      controller: _userIdCtrl,
                                      hintText: 'Enter your username',
                                      textInputAction: TextInputAction.next,
                                      keyboardType: TextInputType.emailAddress,
                                      autofillHints: const [
                                        AutofillHints.username,
                                      ],
                                      validator: (value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return 'Username is required.';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: compact ? 8 : 11),

                                    // Password
                                    CustomLoginTextField(
                                      label: 'Password',
                                      labelIcon: Icons.lock_outline_rounded,
                                      fieldIcon: Icons.lock_rounded,
                                      controller: _passwordCtrl,
                                      hintText: 'Enter your password',
                                      obscureText: _obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      onFieldSubmitted: (_) => _submit(),
                                      suffix: IconButton(
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 34,
                                          minHeight: 34,
                                        ),
                                        tooltip: _obscurePassword
                                            ? 'Show password'
                                            : 'Hide password',
                                        onPressed: () => setState(
                                          () => _obscurePassword =
                                              !_obscurePassword,
                                        ),
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          size: 20,
                                          color: LoginPalette.deepNavy
                                              .withValues(alpha: 0.78),
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Password is required.';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: compact ? 6 : 10),

                                    // Remember Me + Forgot Password
                                    RememberMeSection(
                                      rememberMe: _rememberMe,
                                      onRememberMeChanged: (value) =>
                                          setState(() => _rememberMe = value),
                                      onForgotPassword: () =>
                                          context.push('/forgot-password'),
                                    ),
                                    SizedBox(height: compact ? 10 : 12),

                                    // Primary Gradient Login Button
                                    LoginButton(
                                      label: 'Login',
                                      isLoading: isLoading,
                                      onPressed: isLoading ? null : _submit,
                                    ),
                                    SizedBox(height: compact ? 12 : 14),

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
