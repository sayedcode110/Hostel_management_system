import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class SuperAdminController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Firestore collections
  CollectionReference<Map<String, dynamic>> get hostelsCollection =>
      _firestore.collection('hostels');

  CollectionReference<Map<String, dynamic>> get usersCollection =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get studentsCollection =>
      _firestore.collection('students');

  CollectionReference<Map<String, dynamic>> get activitiesCollection =>
      _firestore.collection('activity_logs');

  // Total non-archived hostels
  Stream<int> get totalHostels {
    return hostelsCollection.snapshots().map(
      (snapshot) =>
          snapshot.docs.where((doc) => doc.data()['archived'] != true).length,
    );
  }

  // Active non-archived hostels
  Stream<int> get activeHostels {
    return hostelsCollection.snapshots().map(
      (snapshot) => snapshot.docs.where((doc) {
        final data = doc.data();
        return data['archived'] != true && data['status'] == 'active';
      }).length,
    );
  }

  // Total owners
  Stream<int> get totalOwners {
    return usersCollection
        .where('role', isEqualTo: 'owner')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Active owners
  Stream<int> get activeOwners {
    return usersCollection
        .where('role', isEqualTo: 'owner')
        .where('status', isEqualTo: 'active')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Total residents from students collection
  Stream<int> get totalResidents {
    return studentsCollection.snapshots().map(
      (snapshot) => snapshot.docs.length,
    );
  }

  // Recent hostel registrations
  // Archived records will be filtered in the dashboard.
  Stream<QuerySnapshot<Map<String, dynamic>>> get recentHostels {
    return hostelsCollection.orderBy('createdAt', descending: true).snapshots();
  }

  // Recent owners
  Stream<QuerySnapshot<Map<String, dynamic>>> get recentOwners {
    return usersCollection
        .where('role', isEqualTo: 'owner')
        .orderBy('createdAt', descending: true)
        .limit(5)
        .snapshots();
  }

  // Recent activities
  Stream<QuerySnapshot<Map<String, dynamic>>> get recentActivities {
    return activitiesCollection
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots();
  }

  // Save activity record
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
