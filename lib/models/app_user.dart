enum UserRole { superAdmin, owner, admin, student }
class AppUser {
  final String id, name, email, phone, hostelId;
  final UserRole role;
  const AppUser({required this.id, required this.name, required this.email, required this.phone, required this.hostelId, required this.role});
}
