import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_providers.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/gradient_background.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({Key? key}) : super(key: key);

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final emailCtrl = TextEditingController();
  String message = '';
  String error = '';
  bool isLoading = false;

  @override
  void dispose() {
    emailCtrl.dispose();
    super.dispose();
  }

  bool _validateEmail(String e) {
    return e.contains('@') && e.trim().length >= 5;
  }

  Future<void> _sendReset() async {
    final email = emailCtrl.text.trim();
    if (!_validateEmail(email)) {
      setState(() {
        error = 'Enter a valid email';
        message = '';
      });
      return;
    }

    setState(() {
      error = '';
      message = '';
      isLoading = true;
    });

    final authService = ref.read(authServiceProvider);

    try {
      await authService.sendPasswordResetEmail(email);
      if (!mounted) return;
      setState(() {
        message = 'Password reset email sent! Check your inbox.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground.soft(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Forgot Password'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Card(
                  color: AppColors.cardBackground,
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Reset password', style: AppStyles.heading2.copyWith(color: AppColors.textPrimary)),
                        const SizedBox(height: 8),
                        Text(
                          'Enter your account email and we\'ll send a password reset link.',
                          style: AppStyles.body,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          controller: emailCtrl,
                          hintText: 'Email',
                        ),
                        const SizedBox(height: 10),

                        if (error.isNotEmpty)
                          Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.redAccent, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(error, style: const TextStyle(color: Colors.redAccent))),
                            ],
                          ),

                        if (message.isNotEmpty)
                          Row(
                            children: [
                              const Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text(message, style: const TextStyle(color: Colors.green))),
                            ],
                          ),

                        const SizedBox(height: 16),

                        isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            label: 'Send Reset Email',
                            onPressed: _sendReset,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 12),

                        TextButton(
                          onPressed: isLoading ? null : () => Navigator.pop(context),
                          child: const Text('Back to Sign In'),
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
