import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../core/routes/app_routes.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxBool isLoading = false.obs;

  User? get currentUser => _auth.currentUser;

  // --------------------------------
  // INITIAL ROUTE
  // --------------------------------

  Future<String> getInitialRoute() async {
    final user = _auth.currentUser;

    if (user == null) {
      return AppRoutes.login;
    }

    try {
      await user.reload();

      final refreshedUser = _auth.currentUser;

      if (refreshedUser == null) {
        return AppRoutes.login;
      }

      final doc = await _firestore
          .collection('users')
          .doc(refreshedUser.uid)
          .get();

      if (!doc.exists) {
        await _auth.signOut();
        return AppRoutes.login;
      }

      final data = doc.data();

      if (data == null) {
        await _auth.signOut();
        return AppRoutes.login;
      }

      final error = _accessError(data);

      if (error != null) {
        await _auth.signOut();
        return AppRoutes.login;
      }

      final route = _getDashboardRoute(data['role']);

      if (route == null) {
        await _auth.signOut();
        return AppRoutes.login;
      }

      return route;
    } on FirebaseAuthException {
      return AppRoutes.login;
    } catch (e) {
      return AppRoutes.login;
    }
  }

  // --------------------------------
  // LOGIN
  // --------------------------------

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
        Get.snackbar('Access Denied', 'User profile nahi mila');
        return;
      }

      final data = doc.data();

      if (data == null) {
        await _auth.signOut();
        Get.snackbar('Access Denied', 'User profile invalid hai');
        return;
      }

      final error = _accessError(data);

      if (error != null) {
        await _auth.signOut();
        Get.snackbar('Access Denied', error);
        return;
      }

      final route = _getDashboardRoute(data['role']);

      if (route == null) {
        await _auth.signOut();

        Get.snackbar(
          'Portal Unavailable',
          'Is role ka dashboard abhi configured nahi hai.',
        );
        return;
      }

      Get.offAllNamed(route);
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed';

      switch (e.code) {
        case 'user-not-found':
        case 'invalid-credential':
        case 'wrong-password':
          message = 'Email ya password incorrect hai';
          break;

        case 'invalid-email':
          message = 'Email address valid nahi hai';
          break;

        case 'user-disabled':
          message = 'Account disabled hai';
          break;

        case 'network-request-failed':
          message = 'Internet connection check karo';
          break;

        case 'too-many-requests':
          message = 'Bohat zyada attempts. Kuch der baad try karo.';
          break;
      }

      Get.snackbar('Login Error', message);
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------
  // ACCESS VALIDATION
  // --------------------------------

  String? _accessError(Map<String, dynamic> data) {
    final status = (data['status'] ?? '').toString().trim().toLowerCase();

    if (status != 'active') {
      return 'Account inactive hai';
    }

    final role = (data['role'] ?? '').toString().trim().toLowerCase();

    if (_getDashboardRoute(role) == null) {
      return 'Is user role ka dashboard available nahi hai';
    }

    if (role == 'admin' || role == 'hostel_admin') {
      final hostelId = (data['hostelId'] ?? data['hostel_id'] ?? '')
          .toString()
          .trim();

      if (hostelId.isEmpty) {
        return 'Is admin ko koi hostel assign nahi hai';
      }
    }

    return null;
  }

  // --------------------------------
  // ROLE-BASED ROUTING
  // --------------------------------

  String? _getDashboardRoute(dynamic role) {
    switch (role?.toString().trim().toLowerCase()) {
      case 'super_admin':
        return AppRoutes.superAdminLayout;

      case 'owner':
        return AppRoutes.ownerLayout;

      case 'admin':
      case 'hostel_admin':
        return AppRoutes.adminDashboard;

      // User portal is not configured yet.
      case 'user':
        return null;

      default:
        return null;
    }
  }

  // --------------------------------
  // SUPER ADMIN VERIFICATION
  // --------------------------------

  Future<bool> _isSuperAdmin(User user) async {
    final doc = await _firestore.collection('users').doc(user.uid).get();

    if (!doc.exists) return false;

    final data = doc.data();

    if (data == null) return false;

    return data['role'] == 'super_admin' && data['status'] == 'active';
  }

  // --------------------------------
  // UPDATE SUPER ADMIN EMAIL
  // --------------------------------

  Future<void> updateAdminEmail(String newEmail) async {
    final email = newEmail.trim().toLowerCase();

    if (email.isEmpty || !GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Valid email address enter karo');
      return;
    }

    if (isLoading.value) return;

    DocumentReference<Map<String, dynamic>>? docRef;

    try {
      isLoading.value = true;

      final user = _auth.currentUser;

      if (user == null) {
        Get.snackbar('Error', 'Please login first');
        return;
      }

      if (!await _isSuperAdmin(user)) {
        Get.snackbar(
          'Access Denied',
          'Only active Super Admin can update email',
        );
        return;
      }

      if (user.email?.toLowerCase() == email) {
        Get.snackbar('Error', 'Ye email already use ho rahi hai');
        return;
      }

      docRef = _firestore.collection('users').doc(user.uid);

      await user.verifyBeforeUpdateEmail(email);

      await docRef.update({'pendingEmail': email});

      Get.snackbar(
        'Verification Sent',
        'New Gmail inbox mein verification link check karo.',
      );
    } on FirebaseAuthException catch (e) {
      String message = e.message ?? 'Email update failed';

      if (e.code == 'requires-recent-login') {
        message = 'Security ke liye dobara login karo, phir try karo.';
      } else if (e.code == 'email-already-in-use') {
        message = 'Ye email kisi aur Firebase account mein use ho rahi hai.';
      } else if (e.code == 'invalid-email') {
        message = 'Email address valid nahi hai.';
      }

      Get.snackbar('Email Update Error', message);
    } catch (e) {
      Get.snackbar('Error', 'Something went wrong: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------
  // SYNC EMAIL AFTER VERIFICATION
  // --------------------------------

  Future<void> syncAdminEmailAfterVerification() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final user = _auth.currentUser;

      if (user == null) {
        Get.snackbar('Error', 'Please login first');
        return;
      }

      await user.reload();

      final refreshedUser = _auth.currentUser;

      if (refreshedUser == null || refreshedUser.email == null) {
        Get.snackbar('Error', 'User information unavailable');
        return;
      }

      if (!await _isSuperAdmin(refreshedUser)) {
        Get.snackbar('Access Denied', 'Active Super Admin profile not found');
        return;
      }

      final docRef = _firestore.collection('users').doc(refreshedUser.uid);

      final doc = await docRef.get();
      final data = doc.data();

      if (data == null) {
        Get.snackbar('Error', 'Firestore profile not found');
        return;
      }

      final pendingEmail = data['pendingEmail'];

      if (pendingEmail == null ||
          refreshedUser.email!.toLowerCase() !=
              pendingEmail.toString().toLowerCase()) {
        Get.snackbar(
          'Verification Pending',
          'Pehle new Gmail ka verification link complete karo.',
        );
        return;
      }

      await docRef.update({
        'email': refreshedUser.email,
        'pendingEmail': FieldValue.delete(),
      });

      Get.snackbar(
        'Success',
        'Firebase aur Firestore email successfully synchronized.',
      );
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', e.message ?? 'Email sync failed');
    } catch (e) {
      Get.snackbar('Error', 'Email synchronization failed: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // --------------------------------
  // LOGOUT
  // --------------------------------

  Future<void> logout() async {
    try {
      await _auth.signOut();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar('Error', 'Logout failed: $e');
    }
  }
}
