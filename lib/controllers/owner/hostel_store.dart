import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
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

// ---------- Roles ----------
const roleOwner = 'owner';
const roleHostelAdmin = 'hostel_admin';

class HostelAdmin {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final bool active;
  final DateTime createdAt;

  const HostelAdmin({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.active,
    required this.createdAt,
  });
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

  /// Hostel admins of this hostel (only loaded for the owner).
  final List<HostelAdmin> admins = [];

  bool isLoading = true;
  String? error;

  /// Display name of the logged-in person (owner OR admin).
  String ownerName = '';
  String? hostelId;

  /// 'owner' or 'hostel_admin'
  String role = roleOwner;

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

  // ---------- Permissions ----------
  bool get isOwner => role == roleOwner;
  bool get isHostelAdmin => role == roleHostelAdmin;
  String get roleLabel => isOwner ? 'Owner' : 'Hostel Admin';

  bool get canEditHostelInfo => isOwner;
  bool get canManageAdmins => isOwner;
  bool get canDeleteRoom => isOwner;
  bool get canDeletePayment => isOwner;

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

      // Disabled account check (uses `status`, same as the login check)
      final st = userData?['status'];
      if (userData?['active'] == false || (st != null && st != 'active')) {
        throw 'This account has been disabled. Contact the hostel owner.';
      }

      role = (userData?['role'] as String?) == roleHostelAdmin
          ? roleHostelAdmin
          : roleOwner;

      ownerName =
          (userData?['full_name'] as String?) ??
          (userData?['full name'] as String?) ??
          (userData?['name'] as String?) ??
          '';

      final fromUser = userData?['hostel_id'] ?? userData?['hostelId'];
      hostelId = (fromUser is String && fromUser.isNotEmpty) ? fromUser : null;

      // 2) Fallback (OWNERS only). Admins are strictly tied to hostel_id.
      if (hostelId == null && isOwner) {
        final h = await _db
            .collection('hostels')
            .where('owner_id', isEqualTo: uid)
            .limit(1)
            .get();
        if (h.docs.isNotEmpty) {
          hostelId = h.docs.first.id;
        }
      }

      if (hostelId == null) {
        throw isOwner
            ? 'No hostel assigned to this owner'
            : 'No hostel assigned to this admin';
      }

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

      debugPrint(
        'Hostel -> ID: $hostelId, Name: $hostelName, User: $ownerName, Role: $role',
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

      // 8) Live admins stream (OWNER only). Not fatal on error.
      if (isOwner) {
        _subs.add(
          _db
              .collection('users')
              .where('hostel_id', isEqualTo: hostelId)
              .where('role', isEqualTo: roleHostelAdmin)
              .snapshots()
              .listen((snap) {
                admins
                  ..clear()
                  ..addAll(snap.docs.map(_adminFromDoc));
                admins.sort((a, b) => a.fullName.compareTo(b.fullName));
                notifyListeners();
              }, onError: (e) => debugPrint('Admins stream error: $e')),
        );
      }
    } catch (e) {
      debugPrint('HostelStore start error: $e');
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
    admins.clear();
    _roomsLoaded = false;
    _studentsLoaded = false;
    _paymentsLoaded = false;
    hostelId = null;
    role = roleOwner;
    ownerName = '';
    hostelName = '';
    hostelAddress = '';
    ownerEmail = '';
    hostelPhone = '';
    hostelDescription = '';
    hostelFacilities.clear();
  }

  /// Stops all listeners and signs the user out.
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

  HostelAdmin _adminFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final t = m['created_at'];
    return HostelAdmin(
      uid: d.id,
      fullName: (m['full_name'] ?? '').toString(),
      email: (m['email'] ?? '').toString(),
      phone: (m['phone'] ?? '').toString(),
      // `status` is the source of truth (same field the login checks).
      active: m['status'] == null
          ? m['active'] != false
          : m['status'] == 'active',
      createdAt: t is Timestamp ? t.toDate() : DateTime.now(),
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
  String get currentMonthKey {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}';
  }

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

  int rentOf(Student s) => roomById(s.roomId)?.rentPerBed ?? 0;

  List<PaymentRecord> paymentsOf(String studentId) => payments
      .where((p) => p.studentId == studentId && p.month == currentMonthKey)
      .toList();

  int paidOf(Student s) => paymentsOf(s.id).fold(0, (sum, p) => sum + p.amount);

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
      'recordedBy': FirebaseAuth.instance.currentUser?.uid,
      'recordedByName': ownerName,
    });
    return null;
  }

  Future<void> deletePayment(String paymentId) async {
    if (!canDeletePayment) return;
    await _db.collection('payments').doc(paymentId).delete();
  }

  // ---------- Flags (matched by CNIC, across all hostels) ----------
  List<StudentFlag> flagsForCnic(String cnic) {
    final c = normalizeCnic(cnic);
    if (c.length != 13) return [];
    return flags.where((f) => f.cnic == c).toList();
  }

  List<StudentFlag> flagsFor(Student s) => flagsForCnic(s.cnic);

  List<StudentFlag> otherHostelFlagsFor(Student s) =>
      flagsFor(s).where((f) => f.hostelId != hostelId).toList();

  StudentFlag? ownFlagFor(Student s) {
    for (final f in flagsFor(s)) {
      if (f.hostelId == hostelId) return f;
    }
    return null;
  }

  bool isFlagged(Student s) => flagsFor(s).isNotEmpty;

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

  Future<void> removeFlag(Student student) async {
    final own = ownFlagFor(student);
    if (own == null) return;
    await _db.collection('student_flags').doc(own.id).delete();
  }

  // ---------- Hostel admins (OWNER only) ----------
  static const _secondaryAppName = 'adminCreator';

  /// A second Firebase app, so creating the admin's login does NOT sign the
  /// owner out of the main app.
  Future<FirebaseApp> _secondaryApp() async {
    try {
      return Firebase.app(_secondaryAppName);
    } catch (_) {
      return Firebase.initializeApp(
        name: _secondaryAppName,
        options: Firebase.app().options,
      );
    }
  }

  /// Returns null on success, or an error message to show the user.
  Future<String?> createAdmin({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (!canManageAdmins) return 'Only the owner can add admins';
    if (hostelId == null) return 'No hostel found';
    if (fullName.trim().isEmpty) return 'Enter the admin name';
    final mail = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail)) {
      return 'Enter a valid email';
    }
    if (password.length < 6) return 'Password must be at least 6 characters';

    final ownerUid = FirebaseAuth.instance.currentUser?.uid;
    FirebaseAuth? secondaryAuth;
    try {
      final app = await _secondaryApp();
      secondaryAuth = FirebaseAuth.instanceFor(app: app);

      final cred = await secondaryAuth.createUserWithEmailAndPassword(
        email: mail,
        password: password,
      );
      final newUid = cred.user!.uid;

      // Written with the OWNER's session (main app).
      await _db.collection('users').doc(newUid).set({
        'full_name': fullName.trim(),
        'email': mail,
        'phone': phone.trim(),
        'role': roleHostelAdmin,
        'hostel_id': hostelId,
        'status': 'active', // required by AuthController login check
        'active': true,
        'created_by': ownerUid,
        'created_at': Timestamp.now(),
      });
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered';
        case 'invalid-email':
          return 'Enter a valid email';
        case 'weak-password':
          return 'Password is too weak';
        default:
          return e.message ?? 'Could not create the admin account';
      }
    } catch (e) {
      return 'Could not create admin: $e';
    } finally {
      try {
        await secondaryAuth?.signOut();
      } catch (_) {}
    }
  }

  /// Disable / re-enable an admin. A disabled admin cannot log in.
  Future<void> setAdminActive(String adminUid, bool active) async {
    if (!canManageAdmins) return;
    await _db.collection('users').doc(adminUid).update({
      'active': active,
      'status': active ? 'active' : 'inactive',
    });
  }

  /// Sends a password-reset email to the admin.
  Future<String?> sendAdminPasswordReset(String email) async {
    if (!canManageAdmins) return 'Only the owner can do this';
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not send reset email';
    }
  }

  // ---------- Actions ----------
  Future<void> updateHostelInfo({
    required String name,
    required String address,
    required String phone,
    required String description,
    required List<String> facilities,
  }) async {
    if (hostelId == null || !canEditHostelInfo) return;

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
    // Payments of this student are deleted too.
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
    if (!canDeleteRoom) return false;
    if (occupantsOf(roomId).isNotEmpty) return false;
    await _db.collection('rooms').doc(roomId).delete();
    return true;
  }
}
