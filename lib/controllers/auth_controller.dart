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

      // status, role aur hostel_admin ki hostel_id check
      if (_accessError(data) != null) {
        await _auth.signOut();
        return AppRoutes.login;
      }

      return _getDashboardRoute(data['role'])!;
    } catch (e) {
      // Network error par session sign-out nahi karni
      return AppRoutes.login;
    }
  }

  // Firebase Login
  Future<void> login(String email, String password) async {
    if (isLoading.value) return;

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

      final error = _accessError(data);
      if (error != null) {
        await _auth.signOut();
        Get.snackbar('Access Denied', error);
        return;
      }

      Get.offAllNamed(_getDashboardRoute(data['role'])!);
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

  /// Returns null if this user may enter the app, otherwise the message
  /// to show. Used by both login() and getInitialRoute().
  String? _accessError(Map<String, dynamic> data) {
    if (data['status'] != 'active') {
      return 'Account inactive hai';
    }

    final role = data['role'];

    if (_getDashboardRoute(role) == null) {
      return 'User role configured nahi hai';
    }

    // Hostel admin must be tied to a hostel
    if (role == 'hostel_admin') {
      final hid = data['hostel_id'];
      if (hid is! String || hid.isEmpty) {
        return 'Is admin ko koi hostel assign nahi hai';
      }
    }

    return null;
  }

  // Role-Based Routing
  String? _getDashboardRoute(dynamic role) {
    switch (role) {
      case 'super_admin':
        return AppRoutes.superAdminLayout;

      case 'owner':
        return AppRoutes.ownerLayout;

      // Owner ka banaya hua hostel admin: SAME owner panel,
      // HostelStore role ke hisaab se data aur permissions load karta hai.
      case 'hostel_admin':
        return AppRoutes.ownerLayout;

      case 'admin':
        return AppRoutes.adminDashboard;

      case 'user':
        return null;

      default:
        // Unknown role: deny (pehle yahan login return hota tha, jis se
        // user sign-in reh kar login screen par atak jata tha)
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
