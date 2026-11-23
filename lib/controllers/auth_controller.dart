import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Loading state — UI mein spinner dikhane ke liye
  var isLoading = false.obs;

  // Current user
  User? get currentUser => _auth.currentUser;

  // SIGN UP — Auth + Firestore dono mein data save
  Future<UserCredential> signUp(
    String name,
    String email,
    String password,
  ) async {
    try {
      isLoading.value = true;

      // 1. Firebase Auth mein user banao
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // 2. Display name set karo
      await credential.user?.updateDisplayName(name.trim());

      // 3. Firestore mein user ka data save karo
      // Self sign-up is always a plain 'user'. Owners/admins are created
      // by the super admin / owner, and flags live in the 'flags' collection.
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'uid': credential.user!.uid,
        'name': name.trim(),
        'email': email.trim(),
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return credential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Signup failed');
    } finally {
      isLoading.value = false;
    }
  }

  // LOGIN
  Future<UserCredential> login(String email, String password) async {
    try {
      isLoading.value = true;
      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Login failed');
    } finally {
      isLoading.value = false;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}