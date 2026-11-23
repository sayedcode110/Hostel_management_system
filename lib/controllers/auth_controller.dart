import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:hostels_management_system/Models/user_model.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  var isLoading = false.obs;
  User? get currentUser => _auth.currentUser;

  // SIGN UP
  Future<UserCredential> signUp(
    String name,
    String email,
    String password,
  ) async {
    try {
      isLoading.value = true;
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      UserModel newUser = UserModel(
        uid: credential.user!.uid,
        fullName: name.trim(),
        email: email.trim(),
        role: 'resident',
        status: 'active',
      );

      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set(newUser.toMap());
      await _auth.signOut();
      return credential;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Signup failed');
    } finally {
      isLoading.value = false;
    }
  }

  // LOGIN (Yahan Debug lines add ki hain)
  Future<UserCredential> login(String email, String password) async {
    try {
      isLoading.value = true;

      print("DEBUG: Trying to login with: $email");

      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      print("DEBUG: Login successful! User UID: ${cred.user?.uid}");
      return cred;
    } on FirebaseAuthException catch (e) {
      print("DEBUG: LOGIN ERROR CODE: ${e.code}");
      print("DEBUG: LOGIN ERROR MESSAGE: ${e.message}");
      throw Exception(e.message ?? 'Login failed');
    } finally {
      isLoading.value = false;
    }
  }

  Future<String> getUserRole() async {
    try {
      if (_auth.currentUser == null) {
        print("DEBUG: No user is logged in.");
        return 'login';
      }

      print("DEBUG: User UID is: ${_auth.currentUser!.uid}");

      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        var data = doc.data() as Map<String, dynamic>;
        print("DEBUG: User data found: $data");
        return data['role']?.toString() ?? 'resident';
      } else {
        print("DEBUG: No data found in Firestore for this user.");
        return 'login';
      }
    } catch (e) {
      print("DEBUG: Error getting role: $e");
      return 'login';
    }
  }

  // OWNER ACCOUNT
  Future<String> createOwnerAccount(
    String name,
    String email,
    String password,
  ) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await _firestore.collection('users').doc(credential.user!.uid).set({
        'uid': credential.user!.uid,
        'fullName': name.trim(),
        'email': email.trim(),
        'role': 'owner',
        'status': 'active',
      });

      return credential.user!.uid;
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'Owner account failed');
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}
