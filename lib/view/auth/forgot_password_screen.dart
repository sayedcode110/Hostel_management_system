import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:hostels_management_system/core/widgets/auth_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> sendResetEmail() async {
    if (isLoading) return;

    if (!formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );

      if (!mounted) return;

      Get.snackbar(
        'Email Sent',
        'If an account exists for this email, a password reset link will be sent.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AuthColors.teal,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message = 'Unable to send reset email. Try again.';

      if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'network-request-failed') {
        message = 'Check your internet connection.';
      } else if (e.code == 'too-many-requests') {
        message = 'Too many attempts. Please try again later.';
      }

      Get.snackbar(
        'Password Reset Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AuthColors.error,
        colorText: Colors.white,
      );
    } catch (e) {
      if (!mounted) return;

      Get.snackbar(
        'Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      form: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AuthHeader(
              eyebrow: 'ACCOUNT RECOVERY',
              title: 'Forgot password?',
              subtitle: 'Enter your registered email address to receive a password reset link.',
            ),

            const SizedBox(height: 28),

            const AuthLabel('Email Address'),

            const SizedBox(height: 8),

            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => sendResetEmail(),
              style: authFieldTextStyle,
              decoration: authInputDecoration(
                'Enter your email address',
                Icons.email_outlined,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email is required';
                }

                if (!GetUtils.isEmail(value.trim())) {
                  return 'Enter a valid email address';
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            AuthButton(
              label: 'Send reset link',
              loading: isLoading,
              onPressed: sendResetEmail,
            ),

            const SizedBox(height: 10),

            Center(
              child: TextButton.icon(
                onPressed: isLoading ? null : () => Get.back(),
                icon: const Icon(
                  Icons.arrow_back,
                  size: 16,
                  color: AuthColors.teal,
                ),
                label: const Text(
                  'Back to login',
                  style: TextStyle(
                    color: AuthColors.teal,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            const AuthFooter(),
          ],
        ),
      ),
    );
  }
}
