import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../core/routes/app_routes.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final isLoading = false.obs;

  // App start hone par logged-in user check
  Future<String> getInitialRoute() async {
    final user = _auth.currentUser;

    if (user == null) {
      return AppRoutes.login;
    }

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (!doc.exists) {
        await _auth.signOut();
        return AppRoutes.login;
      }

      final data = doc.data()!;

      if (data['status'] != 'active') {
        await _auth.signOut();
        return AppRoutes.login;
      }

      final route = _getDashboardRoute(data['role']);

      if (route == null) {
        await _auth.signOut();
        return AppRoutes.login;
      }

      return route;
    } catch (e) {
      // Network error par session sign-out nahi karni
      return AppRoutes.login;
    }
  }

  // Firebase Login
  Future<void> login(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Email aur password enter karo');
      return;
    }

    try {
      isLoading.value = true;

      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        Get.snackbar('Error', 'User authentication failed');
        return;
      }

      final doc = await _firestore.collection('users').doc(user.uid).get();

      if (!doc.exists) {
        await _auth.signOut();
        Get.snackbar('Error', 'User profile nahi mila');
        return;
      }

      final data = doc.data()!;

      if (data['status'] != 'active') {
        await _auth.signOut();
        Get.snackbar('Access Denied', 'Account inactive hai');
        return;
      }

      final route = _getDashboardRoute(data['role']);

      if (route == null) {
        await _auth.signOut();
        Get.snackbar('Access Denied', 'User role configured nahi hai');
        return;
      }

      Get.offAllNamed(route);
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed';

      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password') {
        message = 'Email ya password incorrect hai';
      } else if (e.code == 'invalid-email') {
        message = 'Email address valid nahi hai';
      } else if (e.code == 'user-disabled') {
        message = 'Account disabled hai';
      } else if (e.code == 'network-request-failed') {
        message = 'Internet connection check karo';
      }

      Get.snackbar('Login Error', message);
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Role-Based Routing
  String? _getDashboardRoute(dynamic role) {
    switch (role) {
      case 'super_admin':
        return AppRoutes.superAdminLayout;

      case 'owner':
        return AppRoutes.ownerDashboard;

      case 'admin':
      case 'hostel_admin':
        return AppRoutes.adminDashboard;

      // User dashboard route abhi project mein available nahi
      case 'user':
        return null;

      default:
        return null;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _auth.signOut();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar('Error', 'Logout failed: $e');
    }
  }
}
