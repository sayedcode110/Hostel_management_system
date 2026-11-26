import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class SuperAdminController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<int> get totalHostels {
    return _firestore
        .collection('hostels')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<int> get totalOwners {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'owner')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  Stream<int> get totalAdmins {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'admin')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
