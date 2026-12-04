import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class SuperAdminController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  CollectionReference<Map<String, dynamic>> get hostelsCollection =>
      _firestore.collection('hostels');

  CollectionReference<Map<String, dynamic>> get usersCollection =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get activitiesCollection =>
      _firestore.collection('activity_logs');

  // Total Hostels
  Stream<int> get totalHostels {
    return hostelsCollection.snapshots().map((s) => s.docs.length);
  }

  // Active Hostels
  Stream<int> get activeHostels {
    return hostelsCollection
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Total Owners
  Stream<int> get totalOwners {
    return usersCollection
        .where('role', isEqualTo: 'owner')
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Active Owners
  Stream<int> get activeOwners {
    return usersCollection
        .where('role', isEqualTo: 'owner')
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Total Residents
  Stream<int> get totalResidents {
    return usersCollection
        .where('role', isEqualTo: 'user')
        .snapshots()
        .map((s) => s.docs.length);
  }

  // Recent Hostel Registrations
  Stream<QuerySnapshot<Map<String, dynamic>>> get recentHostels {
    return hostelsCollection
        .orderBy('createdAt', descending: true)
        .limit(5)
        .snapshots();
  }

  // Recent Owners
  Stream<QuerySnapshot<Map<String, dynamic>>> get recentOwners {
    return usersCollection
        .where('role', isEqualTo: 'owner')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .snapshots();
  }

  // Recent Activities
  Stream<QuerySnapshot<Map<String, dynamic>>> get recentActivities {
    return activitiesCollection
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots();
  }

  // Save an activity record
  Future<void> logActivity({
    required String action,
    required String description,
    required String performedBy,
  }) async {
    await activitiesCollection.add({
      'action': action,
      'description': description,
      'performedBy': performedBy,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
