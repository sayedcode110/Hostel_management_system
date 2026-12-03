import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../models/room_model.dart';
import '../../models/student_model.dart';

String formatDate(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

String formatRs(int value) {
  final s = value.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return 'Rs. $b';
}

// ---------- Payment models ----------
enum PaymentMethod { cash, bankTransfer, jazzCash, easypaisa, cheque }

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.jazzCash:
        return 'JazzCash';
      case PaymentMethod.easypaisa:
        return 'Easypaisa';
      case PaymentMethod.cheque:
        return 'Cheque';
    }
  }

  static PaymentMethod fromName(String? name) {
    return PaymentMethod.values.firstWhere(
      (m) => m.name == name,
      orElse: () => PaymentMethod.cash,
    );
  }
}

class PaymentRecord {
  final String id;
  final String studentId;
  final String? roomId;
  final String month; // e.g. 2026-12
  final int amount;
  final PaymentMethod method;
  final String note;
  final DateTime paidAt;

  const PaymentRecord({
    required this.id,
    required this.studentId,
    required this.roomId,
    required this.month,
    required this.amount,
    required this.method,
    required this.note,
    required this.paidAt,
  });
}

// ---------- Flag models ----------
const flagCategories = [
  'Unpaid rent',
  'Property damage',
  'Misbehavior / fights',
  'Rule violation',
  'Fake documents',
  'Other',
];

/// Keeps digits only, so "41301-1234567-1" and "4130112345671" match.
String normalizeCnic(String v) => v.replaceAll(RegExp(r'[^0-9]'), '');

class StudentFlag {
  final String id;
  final String hostelId;
  final String hostelName;
  final String cnic;
  final String studentName;
  final String category;
  final String reason;
  final DateTime flaggedAt;

  const StudentFlag({
    required this.id,
    required this.hostelId,
    required this.hostelName,
    required this.cnic,
    required this.studentName,
    required this.category,
    required this.reason,
    required this.flaggedAt,
  });
}

class HostelStore extends ChangeNotifier {
  HostelStore._();
  static final HostelStore instance = HostelStore._();

  final _db = FirebaseFirestore.instance;
  final List<StreamSubscription> _subs = [];

  final List<Room> rooms = [];
  final List<Student> students = [];
  final List<PaymentRecord> payments = [];

  /// Flags from ALL hostels (matched by CNIC).
  final List<StudentFlag> flags = [];

  bool isLoading = true;
  String? error;

  String ownerName = '';
  String? hostelId;

  // Expanded Hostel Details
  String hostelName = '';
  String hostelAddress = '';
  String ownerEmail = '';
  String hostelPhone = '';
  String hostelDescription = '';
  List<String> hostelFacilities = [];

  bool _roomsLoaded = false;
  bool _studentsLoaded = false;
  bool _paymentsLoaded = false;

  // ---------- Start / stop ----------
  Future<void> start() async {
    await stop();
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw 'Not logged in';

      // 1) Read users/{uid}
      final userDoc = await _db.collection('users').doc(uid).get();
      final userData = userDoc.data();

      ownerName =
          (userData?['full_name'] as String?) ??
          (userData?['full name'] as String?) ??
          (userData?['name'] as String?) ??
          '';

      final fromUser = userData?['hostel_id'] ?? userData?['hostelId'];
      hostelId = (fromUser is String && fromUser.isNotEmpty) ? fromUser : null;

      // 2) Fallback
      if (hostelId == null) {
        final h = await _db
            .collection('hostels')
            .where('owner_id', isEqualTo: uid)
            .limit(1)
            .get();
        if (h.docs.isNotEmpty) {
          hostelId = h.docs.first.id;
        }
      }

      if (hostelId == null) throw 'No hostel assigned to this owner';

      // 3) Fetch full hostel doc
      final hostelDoc = await _db.collection('hostels').doc(hostelId).get();
      final hd = hostelDoc.data();
      if (hd != null) {
        hostelName =
            (hd['hostel_name'] as String?) ??
            (hd['hostel name'] as String?) ??
            (hd['name'] as String?) ??
            'My Hostel';

        hostelAddress = (hd['address'] ?? '').toString();
        ownerEmail = (hd['owner_email'] ?? hd['email'] ?? '').toString();
        hostelPhone = (hd['phone'] ?? '').toString();
        hostelDescription = (hd['description'] ?? '').toString();
        hostelFacilities = List<String>.from(hd['facilities'] ?? []);
      }

      print(
        "DEBUG: Found Hostel -> ID: $hostelId, Name: $hostelName, Owner: $ownerName",
      );

      // 4) Live rooms stream
      _subs.add(
        _db
            .collection('rooms')
            .where('hostelId', isEqualTo: hostelId)
            .snapshots()
            .listen((snap) {
              rooms
                ..clear()
                ..addAll(snap.docs.map(_roomFromDoc));
              rooms.sort((a, b) => a.number.compareTo(b.number));
              _roomsLoaded = true;
              _doneLoading();
            }, onError: _onError),
      );

      // 5) Live students stream
      _subs.add(
        _db
            .collection('students')
            .where('hostelId', isEqualTo: hostelId)
            .snapshots()
            .listen((snap) {
              students
                ..clear()
                ..addAll(snap.docs.map(_studentFromDoc));
              _studentsLoaded = true;
              _doneLoading();
            }, onError: _onError),
      );

      // 6) Live payments stream
      _subs.add(
        _db
            .collection('payments')
            .where('hostelId', isEqualTo: hostelId)
            .snapshots()
            .listen((snap) {
              payments
                ..clear()
                ..addAll(snap.docs.map(_paymentFromDoc));
              payments.sort((a, b) => b.paidAt.compareTo(a.paidAt));
              _paymentsLoaded = true;
              _doneLoading();
            }, onError: _onError),
      );

      // 7) Live flags stream (all hostels, so cross-hostel warnings work).
      // Errors here are NOT fatal: the rest of the app keeps working.
      _subs.add(
        _db.collection('student_flags').snapshots().listen((snap) {
          flags
            ..clear()
            ..addAll(snap.docs.map(_flagFromDoc));
          flags.sort((a, b) => b.flaggedAt.compareTo(a.flaggedAt));
          notifyListeners();
        }, onError: (e) => debugPrint('Flags stream error: $e')),
      );
    } catch (e) {
      print("DEBUG ERROR: $e");
      _onError(e);
    }
  }

  Future<void> stop() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    rooms.clear();
    students.clear();
    payments.clear();
    flags.clear();
    _roomsLoaded = false;
    _studentsLoaded = false;
    _paymentsLoaded = false;
    hostelId = null;
    ownerName = '';
    hostelName = '';
    hostelAddress = '';
    ownerEmail = '';
    hostelPhone = '';
    hostelDescription = '';
    hostelFacilities.clear();
  }

  /// Stops all listeners and signs the owner out.
  Future<void> logout() async {
    await stop();
    await FirebaseAuth.instance.signOut();
  }

  void _doneLoading() {
    if (_roomsLoaded && _studentsLoaded && _paymentsLoaded) isLoading = false;
    notifyListeners();
  }

  void _onError(Object e) {
    error = e.toString();
    isLoading = false;
    notifyListeners();
  }

  // ---------- Doc -> model ----------
  Room _roomFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    return Room(
      id: d.id,
      number: (m['number'] ?? '').toString(),
      floor: _toInt(m['floor']),
      capacity: _toInt(m['capacity']),
      rentPerBed: _toInt(m['rentPerBed']),
    );
  }

  Student _studentFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final joined = m['joinDate'];
    final rid = m['roomId'];
    return Student(
      id: d.id,
      firstName: (m['firstName'] ?? '').toString(),
      surname: (m['surname'] ?? '').toString(),
      fatherName: (m['fatherName'] ?? '').toString(),
      contact: (m['contact'] ?? '').toString(),
      cnic: (m['cnic'] ?? '').toString(),
      address: (m['address'] ?? '').toString(),
      roomId: (rid is String && rid.isNotEmpty) ? rid : null,
      joinDate: joined is Timestamp ? joined.toDate() : DateTime.now(),
    );
  }

  PaymentRecord _paymentFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final paidAt = m['paidAt'];
    final rid = m['roomId'];
    return PaymentRecord(
      id: d.id,
      studentId: (m['studentId'] ?? '').toString(),
      roomId: (rid is String && rid.isNotEmpty) ? rid : null,
      month: (m['month'] ?? '').toString(),
      amount: _toInt(m['amount']),
      method: PaymentMethodX.fromName(m['method'] as String?),
      note: (m['note'] ?? '').toString(),
      paidAt: paidAt is Timestamp ? paidAt.toDate() : DateTime.now(),
    );
  }

  StudentFlag _flagFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final t = m['flaggedAt'];
    return StudentFlag(
      id: d.id,
      hostelId: (m['hostelId'] ?? '').toString(),
      hostelName: (m['hostelName'] ?? '').toString(),
      cnic: (m['cnic'] ?? '').toString(),
      studentName: (m['studentName'] ?? '').toString(),
      category: (m['category'] ?? '').toString(),
      reason: (m['reason'] ?? '').toString(),
      flaggedAt: t is Timestamp ? t.toDate() : DateTime.now(),
    );
  }

  int _toInt(dynamic v) {
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v.trim()) ?? 0;
    return 0;
  }

  // ---------- Lookups ----------
  Room? roomById(String? id) {
    if (id == null) return null;
    for (final r in rooms) {
      if (r.id == id) return r;
    }
    return null;
  }

  List<Student> occupantsOf(String roomId) =>
      students.where((s) => s.roomId == roomId).toList();
  int freeBeds(Room room) => room.capacity - occupantsOf(room.id).length;
  List<Room> get roomsWithFreeBeds =>
      rooms.where((r) => freeBeds(r) > 0).toList();
  List<Student> get unassignedStudents =>
      students.where((s) => s.roomId == null).toList();

  // ---------- Dashboard numbers ----------
  int get totalBeds => rooms.fold(0, (sum, r) => sum + r.capacity);
  int get occupiedBeds => students.where((s) => s.roomId != null).length;
  int get availableBeds => totalBeds - occupiedBeds;
  int get fullRooms => rooms.where((r) => freeBeds(r) <= 0).length;
  double get occupancyRate => totalBeds == 0 ? 0 : occupiedBeds / totalBeds;

  int get monthlyRevenue {
    var total = 0;
    for (final s in students) {
      final room = roomById(s.roomId);
      if (room != null) total += room.rentPerBed;
    }
    return total;
  }

  // ---------- Payments (per month, partial allowed) ----------
  /// e.g. "2026-12". Recomputed on every call, so it rolls over automatically.
  String get currentMonthKey {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}';
  }

  /// e.g. "December 2026"
  String get currentMonthLabel {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final n = DateTime.now();
    return '${names[n.month - 1]} ${n.year}';
  }

  /// Monthly rent of the student's current room.
  int rentOf(Student s) => roomById(s.roomId)?.rentPerBed ?? 0;

  /// This month's payment records of one student (newest first).
  List<PaymentRecord> paymentsOf(String studentId) => payments
      .where((p) => p.studentId == studentId && p.month == currentMonthKey)
      .toList();

  /// Total received from the student this month.
  int paidOf(Student s) => paymentsOf(s.id).fold(0, (sum, p) => sum + p.amount);

  /// Rent still pending for the student this month.
  int remainingOf(Student s) {
    final r = rentOf(s) - paidOf(s);
    return r < 0 ? 0 : r;
  }

  bool isFullyPaid(Student s) => rentOf(s) > 0 && remainingOf(s) == 0;
  bool isPartial(Student s) => paidOf(s) > 0 && remainingOf(s) > 0;
  bool isUnpaid(Student s) => paidOf(s) == 0;

  List<Student> get _assigned =>
      students.where((s) => s.roomId != null).toList();

  int get fullyPaidCount => _assigned.where(isFullyPaid).length;
  int get partialCount => _assigned.where(isPartial).length;
  int get unpaidCount => _assigned.where(isUnpaid).length;

  /// Rent actually collected this month (never more than the rent).
  int get collectedRevenue {
    var total = 0;
    for (final s in _assigned) {
      final paid = paidOf(s);
      final rent = rentOf(s);
      total += paid > rent ? rent : paid;
    }
    return total;
  }

  int get pendingRevenue => monthlyRevenue - collectedRevenue;

  /// Returns null on success, or an error message to show the user.
  Future<String?> addPayment({
    required Student student,
    required int amount,
    required PaymentMethod method,
    String note = '',
  }) async {
    if (hostelId == null) return 'No hostel found';
    if (amount <= 0) return 'Enter an amount greater than 0';

    final remaining = remainingOf(student);
    if (remaining <= 0) return 'Rent for this month is already fully paid';
    if (amount > remaining) {
      return 'Amount is more than the remaining ${formatRs(remaining)}';
    }

    await _db.collection('payments').add({
      'hostelId': hostelId,
      'studentId': student.id,
      'roomId': student.roomId,
      'month': currentMonthKey,
      'amount': amount,
      'method': method.name,
      'note': note.trim(),
      'paidAt': Timestamp.now(),
    });
    return null;
  }

  Future<void> deletePayment(String paymentId) async {
    await _db.collection('payments').doc(paymentId).delete();
  }

  // ---------- Flags (matched by CNIC, across all hostels) ----------
  /// All flags (any hostel) matching this CNIC.
  List<StudentFlag> flagsForCnic(String cnic) {
    final c = normalizeCnic(cnic);
    if (c.length != 13) return [];
    return flags.where((f) => f.cnic == c).toList();
  }

  List<StudentFlag> flagsFor(Student s) => flagsForCnic(s.cnic);

  /// Flags from OTHER hostels only.
  List<StudentFlag> otherHostelFlagsFor(Student s) =>
      flagsFor(s).where((f) => f.hostelId != hostelId).toList();

  /// The flag this hostel placed on the student (if any).
  StudentFlag? ownFlagFor(Student s) {
    for (final f in flagsFor(s)) {
      if (f.hostelId == hostelId) return f;
    }
    return null;
  }

  bool isFlagged(Student s) => flagsFor(s).isNotEmpty;

  /// Returns null on success, or an error message to show the user.
  Future<String?> flagStudent({
    required Student student,
    required String category,
    required String reason,
  }) async {
    if (hostelId == null) return 'No hostel found';
    final cnic = normalizeCnic(student.cnic);
    if (cnic.length != 13) {
      return 'Add a valid 13-digit CNIC to this student first';
    }
    if (reason.trim().length < 10) {
      return 'Write a clear reason (at least 10 characters)';
    }

    await _db.collection('student_flags').doc('${hostelId}_$cnic').set({
      'cnic': cnic,
      'studentName': student.fullName,
      'hostelId': hostelId,
      'hostelName': hostelName,
      'category': category,
      'reason': reason.trim(),
      'flaggedAt': Timestamp.now(),
    });
    return null;
  }

  /// A hostel can only remove its own flag.
  Future<void> removeFlag(Student student) async {
    final own = ownFlagFor(student);
    if (own == null) return;
    await _db.collection('student_flags').doc(own.id).delete();
  }

  // ---------- Actions ----------
  Future<void> updateHostelInfo({
    required String name,
    required String address,
    required String phone,
    required String description,
    required List<String> facilities,
  }) async {
    if (hostelId == null) return;

    await _db.collection('hostels').doc(hostelId).update({
      'hostel_name': name,
      'address': address,
      'phone': phone,
      'description': description,
      'facilities': facilities,
    });

    hostelName = name;
    hostelAddress = address;
    hostelPhone = phone;
    hostelDescription = description;
    hostelFacilities = facilities;
    notifyListeners();
  }

  Future<bool> addStudent({
    required String firstName,
    required String surname,
    required String fatherName,
    required String contact,
    String cnic = '',
    String address = '',
    String? roomId,
  }) async {
    if (roomId != null) {
      final room = roomById(roomId);
      if (room == null || freeBeds(room) <= 0) return false;
    }
    await _db.collection('students').add({
      'hostelId': hostelId,
      'firstName': firstName,
      'surname': surname,
      'fatherName': fatherName,
      'contact': contact,
      'cnic': cnic,
      'address': address,
      'roomId': roomId,
      'joinDate': Timestamp.now(),
    });
    return true;
  }

  Future<bool> assignRoom(String studentId, String? roomId) async {
    final index = students.indexWhere((s) => s.id == studentId);
    if (index == -1) return false;
    final student = students[index];

    if (roomId != null && roomId != student.roomId) {
      final room = roomById(roomId);
      if (room == null || freeBeds(room) <= 0) return false;
    }
    await _db.collection('students').doc(studentId).update({'roomId': roomId});
    return true;
  }

  Future<void> removeStudent(String studentId) async {
    // Delete this student's payment records too.
    // Flags are kept on purpose: they must survive after the student leaves.
    final batch = _db.batch();
    for (final p in payments.where((p) => p.studentId == studentId)) {
      batch.delete(_db.collection('payments').doc(p.id));
    }
    batch.delete(_db.collection('students').doc(studentId));
    await batch.commit();
  }

  Future<bool> addRoom({
    required String number,
    required int floor,
    required int capacity,
    required int rentPerBed,
  }) async {
    final exists = rooms.any(
      (r) => r.number.toLowerCase() == number.trim().toLowerCase(),
    );
    if (exists) return false;
    await _db.collection('rooms').add({
      'hostelId': hostelId,
      'number': number.trim(),
      'floor': floor,
      'capacity': capacity,
      'rentPerBed': rentPerBed,
    });
    return true;
  }

  Future<bool> deleteRoom(String roomId) async {
    if (occupantsOf(roomId).isNotEmpty) return false;
    await _db.collection('rooms').doc(roomId).delete();
    return true;
  }
}
