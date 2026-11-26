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

/// In-memory data for the owner's OWN hostel (no backend yet).
/// Later you can replace the bodies of these methods with Firestore calls.
class HostelStore extends ChangeNotifier {
  HostelStore._() {
    _seed();
  }

  static final HostelStore instance = HostelStore._();

  final List<Room> rooms = [];
  final List<Student> students = [];
  int _idCounter = 0;

  String _newId(String prefix) => '$prefix${++_idCounter}';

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

  // ---------- Numbers for dashboard ----------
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

  // ---------- Actions ----------
  /// Returns false if the chosen room is already full.
  bool addStudent({
    required String firstName,
    required String surname,
    required String fatherName,
    required String contact,
    String cnic = '',
    String address = '',
    String? roomId,
  }) {
    if (roomId != null) {
      final room = roomById(roomId);
      if (room == null || freeBeds(room) <= 0) return false;
    }
    students.add(
      Student(
        id: _newId('s'),
        firstName: firstName,
        surname: surname,
        fatherName: fatherName,
        contact: contact,
        cnic: cnic,
        address: address,
        roomId: roomId,
      ),
    );
    notifyListeners();
    return true;
  }

  /// Move a student to another room, or pass null to unassign.
  /// Returns false if the new room is full.
  bool assignRoom(String studentId, String? roomId) {
    final index = students.indexWhere((s) => s.id == studentId);
    if (index == -1) return false;
    final student = students[index];

    if (roomId != null && roomId != student.roomId) {
      final room = roomById(roomId);
      if (room == null || freeBeds(room) <= 0) return false;
    }
    student.roomId = roomId;
    notifyListeners();
    return true;
  }

  void removeStudent(String studentId) {
    students.removeWhere((s) => s.id == studentId);
    notifyListeners();
  }

  /// Returns false if a room with this number already exists.
  bool addRoom({
    required String number,
    required int floor,
    required int capacity,
    required int rentPerBed,
  }) {
    final exists = rooms.any(
      (r) => r.number.toLowerCase() == number.toLowerCase(),
    );
    if (exists) return false;
    rooms.add(
      Room(
        id: _newId('r'),
        number: number,
        floor: floor,
        capacity: capacity,
        rentPerBed: rentPerBed,
      ),
    );
    notifyListeners();
    return true;
  }

  /// Returns false if students are still living in the room.
  bool deleteRoom(String roomId) {
    if (occupantsOf(roomId).isNotEmpty) return false;
    rooms.removeWhere((r) => r.id == roomId);
    notifyListeners();
    return true;
  }

  // ---------- Demo data ----------
  void _seed() {
    final r101 = Room(
      id: _newId('r'),
      number: '101',
      floor: 1,
      capacity: 2,
      rentPerBed: 8000,
    );
    final r102 = Room(
      id: _newId('r'),
      number: '102',
      floor: 1,
      capacity: 3,
      rentPerBed: 6500,
    );
    final r103 = Room(
      id: _newId('r'),
      number: '103',
      floor: 1,
      capacity: 4,
      rentPerBed: 5000,
    );
    final r104 = Room(
      id: _newId('r'),
      number: '104',
      floor: 1,
      capacity: 2,
      rentPerBed: 8000,
    );
    final r201 = Room(
      id: _newId('r'),
      number: '201',
      floor: 2,
      capacity: 3,
      rentPerBed: 6500,
    );
    final r202 = Room(
      id: _newId('r'),
      number: '202',
      floor: 2,
      capacity: 4,
      rentPerBed: 5000,
    );
    final r203 = Room(
      id: _newId('r'),
      number: '203',
      floor: 2,
      capacity: 2,
      rentPerBed: 8000,
    );
    final r204 = Room(
      id: _newId('r'),
      number: '204',
      floor: 2,
      capacity: 4,
      rentPerBed: 5000,
    );
    rooms.addAll([r101, r102, r103, r104, r201, r202, r203, r204]);

    Student s(
      String first,
      String last,
      String father,
      String phone,
      String address,
      Room? room,
      DateTime joined,
    ) {
      return Student(
        id: _newId('s'),
        firstName: first,
        surname: last,
        fatherName: father,
        contact: phone,
        address: address,
        roomId: room?.id,
        joinDate: joined,
      );
    }

    students.addAll([
      s(
        'Ali',
        'Raza',
        'Muhammad Hanif',
        '0300-1234567',
        'Hyderabad',
        r101,
        DateTime(2026, 8, 10),
      ),
      s(
        'Hamza',
        'Khan',
        'Abdul Qadir',
        '0311-2345678',
        'Larkana',
        r101,
        DateTime(2026, 8, 12),
      ),
      s(
        'Usman',
        'Memon',
        'Ghulam Mustafa',
        '0321-3456789',
        'Karachi',
        r102,
        DateTime(2026, 8, 15),
      ),
      s(
        'Bilal',
        'Soomro',
        'Ali Nawaz',
        '0333-4567890',
        'Dadu',
        r102,
        DateTime(2026, 9, 1),
      ),
      s(
        'Saad',
        'Shaikh',
        'Imtiaz Shaikh',
        '0345-5678901',
        'Sukkur',
        r102,
        DateTime(2026, 9, 3),
      ),
      s(
        'Zain',
        'Abbasi',
        'Noor Muhammad',
        '0301-6789012',
        'Jamshoro',
        r103,
        DateTime(2026, 9, 5),
      ),
      s(
        'Hassan',
        'Jatoi',
        'Rasool Bux',
        '0312-7890123',
        'Nawabshah',
        r103,
        DateTime(2026, 9, 9),
      ),
      s(
        'Danish',
        'Channa',
        'Mir Hassan',
        '0322-8901234',
        'Mirpurkhas',
        r201,
        DateTime(2026, 10, 2),
      ),
      s(
        'Farhan',
        'Lashari',
        'Abdul Karim',
        '0334-9012345',
        'Thatta',
        r201,
        DateTime(2026, 10, 7),
      ),
      s(
        'Kashif',
        'Mallah',
        'Allah Dino',
        '0346-0123456',
        'Badin',
        null,
        DateTime(2026, 11, 20),
      ),
    ]);
  }
}
