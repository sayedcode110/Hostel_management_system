class UserModel {
  final String uid;
  final String fullName; // Yahan bara 'N' hai
  final String email;
  final String role;
  final String status;

  UserModel({
    required this.uid,
    required this.fullName, // Yahan bhi bara 'N' hai
    required this.email,
    required this.role,
    required this.status,
  });

  // Firebase se data lene ke liye (Map se Model)
  factory UserModel.fromMap(Map<String, dynamic> map, String documentId) {
    return UserModel(
      uid: documentId,
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'resident',
      status: map['status'] ?? 'active',
    );
  }

  // Firebase mein data save (Model se Map)
  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName, // Yahan bhi bara 'N'
      'email': email,
      'role': role,
      'status': status,
    };
  }
}
