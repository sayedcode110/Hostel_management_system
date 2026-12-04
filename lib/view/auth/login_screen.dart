import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hostels_management_system/core/widgets/auth_widgets.dart';

import '../../controllers/auth_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController authController = Get.find<AuthController>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool obscurePassword = true;
  bool rememberMe = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (authController.isLoading.value) return; // ignore double taps
    if (formKey.currentState!.validate()) {
      authController.login(
        emailController.text.trim(),
        passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) => AuthShell(form: _buildForm());

  Widget _buildForm() {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthHeader(
            eyebrow: authGreeting(),
            title: 'Welcome back',
            subtitle: 'Sign in to your account to continue',
          ),
          const SizedBox(height: 28),
          const AuthLabel('Email Address'),
          const SizedBox(height: 8),
          TextFormField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: authFieldTextStyle,
            decoration: authInputDecoration(
              'Enter your email address',
              Icons.person_outline,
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
          const SizedBox(height: 18),
          const AuthLabel('Password'),
          const SizedBox(height: 8),
          TextFormField(
            controller: passwordController,
            obscureText: obscurePassword,
            onFieldSubmitted: (_) => _submit(),
            style: authFieldTextStyle,
            decoration: authInputDecoration(
              'Enter your password',
              Icons.lock_outline,
              suffix: ShowHideButton(
                obscured: obscurePassword,
                onTap: () => setState(() => obscurePassword = !obscurePassword),
              ),
            ),
            validator: (value) => (value == null || value.isEmpty)
                ? 'Password is required'
                : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => rememberMe = !rememberMe),
                child: Row(
                  children: [
                    SizedBox(
                      height: 20,
                      width: 20,
                      child: Checkbox(
                        value: rememberMe,
                        activeColor: AuthColors.teal,
                        side: const BorderSide(
                          color: AuthColors.hint,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        onChanged: (v) =>
                            setState(() => rememberMe = v ?? false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Remember me',
                      style: TextStyle(
                        fontSize: 13,
                        color: AuthColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => Get.toNamed('/forgot-password'),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(
                    color: AuthColors.teal,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Obx(
            () => AuthButton(
              label: 'Sign in',
              loading: authController.isLoading.value,
              onPressed: _submit,
            ),
          ),
          const SizedBox(height: 22),
          const AuthFooter(),
        ],
      ),
    );
  }
}
