import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_providers.dart';
import '../../routes/app_routes.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/gradient_background.dart';

class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({Key? key}) : super(key: key);

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  String error = '';
  bool isLoading = false;

  String? emailError;
  String? passwordError;

  bool _validateFields() {
    bool valid = true;
    setState(() {
      emailError = null;
      passwordError = null;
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
    } else if (passwordCtrl.text.length < 4) {
      passwordError = 'Password too short';
      valid = false;
    }

    setState(() {});
    return valid;
  }

  Future<void> _login() async {
    if (!_validateFields()) return;

    setState(() {
      error = '';
      isLoading = true;
    });

    final authService = ref.read(authServiceProvider);

    try {
      final user = await authService.signIn(emailCtrl.text.trim(), passwordCtrl.text.trim());
      if (user != null) {
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, AppRoutes.home);
      }
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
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
  void dispose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground.soft(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Sign In'),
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
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Welcome Back', style: AppStyles.heading2.copyWith(color: AppColors.textPrimary)),
                        const SizedBox(height: 10),

                        CustomTextField(
                          controller: emailCtrl,
                          hintText: 'Email',
                          isPassword: false,
                        ),
                        _buildErrorText(emailError),

                        const SizedBox(height: 14),

                        CustomTextField(
                          controller: passwordCtrl,
                          hintText: 'Password',
                          isPassword: true,
                        ),
                        _buildErrorText(passwordError),

                        if (error.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Row(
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
                        ],

                        const SizedBox(height: 24),

                        isLoading
                            ? const CircularProgressIndicator()
                            : SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            label: 'Login',
                            onPressed: _login,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, AppRoutes.forgotPassword);
                          },
                          child: const Text('Forgot Password?'),
                        ),

                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, AppRoutes.signUp);
                          },
                          child: const Text('Don\'t have an account? Sign Up'),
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
