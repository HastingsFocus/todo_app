import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_providers.dart';
import '../../routes/app_routes.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/gradient_background.dart';

import '../../widgets/custom_textfield.dart'; // import your CustomTextField
import '../../widgets/custom_button.dart';    // import your CustomButton

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({Key? key}) : super(key: key);

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();

  String error = '';
  bool isLoading = false;

  // To hold field-specific error messages
  String? emailError;
  String? passwordError;
  String? confirmError;

  bool _isValidPassword(String password) {
    final regex = RegExp(r'^(?=.*[A-Za-z])(?=.*\d).{6,}$');
    return regex.hasMatch(password);
  }

  bool _validateFields() {
    bool valid = true;

    setState(() {
      emailError = null;
      passwordError = null;
      confirmError = null;
      error = '';
    });

    if (emailCtrl.text.isEmpty) {
      emailError = 'Please enter email';
      valid = false;
    } else if (!emailCtrl.text.contains('@')) {
      emailError = 'Enter a valid email';
      valid = false;
    }

    if (passwordCtrl.text.isEmpty) {
      passwordError = 'Please enter password';
      valid = false;
    } else if (!_isValidPassword(passwordCtrl.text.trim())) {
      passwordError = 'Password must be ≥6 chars and include letters & numbers';
      valid = false;
    }

    if (confirmCtrl.text.isEmpty) {
      confirmError = 'Confirm your password';
      valid = false;
    } else if (confirmCtrl.text != passwordCtrl.text) {
      confirmError = 'Passwords do not match';
      valid = false;
    }

    setState(() {}); // update UI for errors

    return valid;
  }

  Future<void> _register() async {
    if (!_validateFields()) return;

    setState(() {
      error = '';
      isLoading = true;
    });

    final authService = ref.read(authServiceProvider);

    try {
      final user = await authService.signUp(
        emailCtrl.text.trim(),
        passwordCtrl.text.trim(),
      );

      if (user != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Account created — redirecting to Sign In'),
            backgroundColor: Colors.green[700],
            duration: const Duration(milliseconds: 1400),
            behavior: SnackBarBehavior.floating,
          ),
        );

        emailCtrl.clear();
        passwordCtrl.clear();
        confirmCtrl.clear();

        await Future.delayed(const Duration(milliseconds: 1400));
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, AppRoutes.signIn);
      }
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _signUpWithGoogle() async {
    setState(() {
      error = '';
      isLoading = true;
    });

    try {
      final user = await ref.read(authServiceProvider).signInWithGoogle();

      if (user == null) {
        if (mounted) setState(() => isLoading = false);
        return;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome ${user.email ?? ''}! Redirecting...'),
          backgroundColor: Colors.green[700],
          duration: const Duration(milliseconds: 1400),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString());
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  Widget _buildErrorText(String? errorMsg) {
    if (errorMsg == null || errorMsg.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              errorMsg,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground.soft(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Create account'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  color: AppColors.cardBackground,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Welcome', style: AppStyles.heading2.copyWith(color: AppColors.textPrimary)),
                        const SizedBox(height: 6),
                        Text(
                          'Create an account to start organizing your tasks',
                          style: AppStyles.body,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),

                        // Email
                        CustomTextField(
                          controller: emailCtrl,
                          hintText: 'Email',
                          isPassword: false,
                        ),
                        _buildErrorText(emailError),
                        const SizedBox(height: 14),

                        // Password
                        CustomTextField(
                          controller: passwordCtrl,
                          hintText: 'Password',
                          isPassword: true,
                        ),
                        _buildErrorText(passwordError),
                        const SizedBox(height: 14),

                        // Confirm Password
                        CustomTextField(
                          controller: confirmCtrl,
                          hintText: 'Confirm Password',
                          isPassword: true,
                        ),
                        _buildErrorText(confirmError),

                        const SizedBox(height: 12),

                        // General error message (e.g. from server)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: error.isEmpty
                              ? const SizedBox(key: ValueKey('noError'), height: 0)
                              : Padding(
                            key: const ValueKey('error'),
                            padding: const EdgeInsets.only(top: 6, bottom: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.redAccent, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    error,
                                    style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Create account button
                        SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            label: isLoading ? 'Creating...' : 'Create Account',
                            onPressed: isLoading ? () {} : _register,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Google signup
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: isLoading ? null : _signUpWithGoogle,
                            icon: const Icon(Icons.login),
                            label: const Text('Sign up with Google'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              side: BorderSide(color: AppColors.divider),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Already have account
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Already have an account?'),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.pushReplacementNamed(context, AppRoutes.signIn),
                              child: const Text('Sign In'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
