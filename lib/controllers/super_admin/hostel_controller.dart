import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/hostel_model.dart';

class HostelController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<HostelModel> _hostels = [];

  List<HostelModel> get hostels => _hostels;

  bool isLoading = false;
  String? errorMessage;

  // LOAD HOSTELS FROM FIRESTORE
  Future<void> loadHostels() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('hostels').get();

      _hostels.clear();

      for (var doc in snapshot.docs) {
        _hostels.add(HostelModel.fromMap(doc.data(), doc.id));
      }
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  // ADD HOSTEL
  Future<void> addHostel(HostelModel hostel) async {
    try {
      final doc = await _firestore.collection('hostels').add(hostel.toMap());

      _hostels.add(
        HostelModel(
          id: doc.id,
          name: hostel.name,
          owner: hostel.owner,
          location: hostel.location,
          phone: hostel.phone,
          rooms: hostel.rooms,
          students: hostel.students,
          status: hostel.status,
        ),
      );

      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    }
  }

  // UPDATE HOSTEL
  Future<void> updateHostel(int index, HostelModel hostel) async {
    try {
      final oldHostel = _hostels[index];

      await _firestore
          .collection('hostels')
          .doc(oldHostel.id)
          .update(hostel.toMap());

      _hostels[index] = HostelModel(
        id: oldHostel.id,
        name: hostel.name,
        owner: hostel.owner,
        location: hostel.location,
        phone: hostel.phone,
        rooms: hostel.rooms,
        students: hostel.students,
        status: hostel.status,
      );

      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    }
  }

  // UPDATE HOSTEL STATUS
  Future<void> updateStatus(int index, String status) async {
    try {
      final hostel = _hostels[index];

      await _firestore.collection('hostels').doc(hostel.id).update({
        'status': status,
      });

      hostel.status = status;

      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    }
  }

  // DELETE HOSTEL
  Future<void> deleteHostel(int index) async {
    try {
      final hostel = _hostels[index];

      await _firestore.collection('hostels').doc(hostel.id).delete();

      _hostels.removeAt(index);

      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    }
  }

  // SEARCH AND FILTER
  List<HostelModel> searchHostels(String query, String filter) {
    return _hostels.where((hostel) {
      final searchText = query.toLowerCase();

      final matchesSearch =
          hostel.name.toLowerCase().contains(searchText) ||
          hostel.owner.toLowerCase().contains(searchText) ||
          hostel.location.toLowerCase().contains(searchText);

      final matchesFilter = filter == 'All' || hostel.status == filter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // STATISTICS
  int get approvedCount => _hostels.where((h) => h.status == 'Approved').length;

  int get pendingCount => _hostels.where((h) => h.status == 'Pending').length;

  int get rejectedCount => _hostels.where((h) => h.status == 'Rejected').length;
}
