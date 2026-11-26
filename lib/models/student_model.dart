class Student {
  final String id;
  String firstName;
  String surname;
  String fatherName;
  String contact;
  String cnic;
  String address;
  String? roomId;
  DateTime joinDate;

  Student({
    required this.id,
    required this.firstName,
    required this.surname,
    required this.fatherName,
    required this.contact,
    this.cnic = '',
    this.address = '',
    this.roomId,
    DateTime? joinDate,
  }) : joinDate = joinDate ?? DateTime.now();

  String get fullName => '$firstName $surname';
}
