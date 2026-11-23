import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hostels_management_system/controllers/auth_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    print("DEBUG: Splash Screen started.");
    checkLoginStatus();
  }

  void checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 2));

    try {
      final authController = Get.find<AuthController>();
      String role = await authController.getUserRole();

      print("DEBUG: Role received in Splash: $role");

      if (role == 'super_admin') {
        Get.offAllNamed('/super_admin_home');
      } else if (role == 'owner') {
        Get.offAllNamed('/owner_home');
      } else {
        print("DEBUG: Sending back to Login.");
        Get.offAllNamed('/login');
      }
    } catch (e) {
      print("DEBUG: Error in Splash Screen: $e");
      Get.offAllNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
