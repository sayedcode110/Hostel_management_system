class HostelModel {
  final String id;
  final String name;
  final String owner;
  final String location;
  final String phone;
  final String rooms;
  final String students;
  String status;

  HostelModel({
    this.id = '',
    required this.name,
    required this.owner,
    required this.location,
    required this.phone,
    required this.rooms,
    required this.students,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'owner': owner,
      'location': location,
      'phone': phone,
      'rooms': rooms,
      'students': students,
      'status': status,
    };
  }

  factory HostelModel.fromMap(Map<String, dynamic> map, String documentId) {
    return HostelModel(
      id: documentId,
      name: map['name'] ?? '',
      owner: map['owner'] ?? '',
      location: map['location'] ?? '',
      phone: map['phone'] ?? '',
      rooms: map['rooms'] ?? '0',
      students: map['students'] ?? '0',
      status: map['status'] ?? 'Pending',
    );
  }
}
