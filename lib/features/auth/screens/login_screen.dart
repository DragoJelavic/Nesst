import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/constants.dart';
import '../../../core/strings.dart';
import '../../../core/theme.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _nameFocus = FocusNode();

  bool _isSignUp = false;
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _showError(Object error) {
    if (!mounted) return;
    final msg =
        ref.read(authControllerProvider.notifier).errorMessage(error);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.pulse,
      ),
    );
  }

  Future<void> _signInWithApple() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(authControllerProvider.notifier).signInWithApple();
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitEmailForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      if (_isSignUp) {
        await ref.read(authControllerProvider.notifier).signUpWithEmail(
              _emailController.text.trim(),
              _passwordController.text,
              _nameController.text.trim(),
            );
      } else {
        await ref.read(authControllerProvider.notifier).signInWithEmail(
              _emailController.text.trim(),
              _passwordController.text,
            );
      }
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(S.fieldRequiredEmail),
          backgroundColor: AppColors.pulse,
        ),
      );
      return;
    }
    try {
      await ref.read(authControllerProvider.notifier).resetPassword(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(S.passwordResetSent)),
        );
      }
    } catch (e) {
      _showError(e);
    }
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      filled: true,
      fillColor: AppColors.card,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.faithBg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: AutofillGroup(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 80),

                    // Logo — faith serif for warm first impression
                    Text(
                      'Nesst',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      S.appSubtitle,
                      style: AppTheme.faithPatronage,
                    ),
                    const SizedBox(height: 48),

                    // Apple Sign In
                    SizedBox(
                      width: double.infinity,
                      child: AbsorbPointer(
                        absorbing: _isLoading,
                        child: Opacity(
                          opacity: _isLoading ? 0.5 : 1.0,
                          child: SignInWithAppleButton(
                            onPressed: _signInWithApple,
                            style: SignInWithAppleButtonStyle.black,
                            height: 52,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Divider
                    Row(
                      children: [
                        const Expanded(child: Divider(color: AppColors.faithWarm)),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          child: Text(
                            S.orContinueWithEmail,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.gray),
                          ),
                        ),
                        const Expanded(child: Divider(color: AppColors.faithWarm)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Name field (sign-up only, before email)
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      child: _isSignUp
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.md),
                              child: TextFormField(
                                controller: _nameController,
                                focusNode: _nameFocus,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.name],
                                onFieldSubmitted: (_) =>
                                    _emailFocus.requestFocus(),
                                decoration: _fieldDecoration(S.name),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? S.fieldRequiredName
                                    : null,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // Email field
                    TextFormField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      onFieldSubmitted: (_) =>
                          _passwordFocus.requestFocus(),
                      decoration: _fieldDecoration(S.email),
                      validator: (v) => (v == null || v.isEmpty)
                          ? S.fieldRequiredEmail
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Password field with visibility toggle
                    TextFormField(
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: [
                        _isSignUp
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      onFieldSubmitted: (_) => _submitEmailForm(),
                      decoration: _fieldDecoration(S.password).copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: AppColors.gray,
                            size: 20,
                          ),
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (v) => (v == null || v.isEmpty)
                          ? S.fieldRequiredPassword
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Primary button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _isLoading ? null : _submitEmailForm,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.button),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.card,
                                ),
                              )
                            : Text(
                                _isSignUp ? S.createAccount : S.signIn,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // Toggle sign-in/sign-up + forgot password
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () =>
                              setState(() => _isSignUp = !_isSignUp),
                          child: Text(
                            _isSignUp ? S.signIn : S.createAccount,
                            style: const TextStyle(color: AppColors.accent),
                          ),
                        ),
                        if (!_isSignUp)
                          TextButton(
                            onPressed: _resetPassword,
                            child: Text(
                              S.forgotPassword,
                              style: TextStyle(
                                color: AppColors.accent.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
