class Roles {
  static const superAdmin = 'super_admin';
  static const owner = 'owner';
  static const admin = 'admin';
  static const user = 'user';

  static String label(String r) => switch (r) {
    superAdmin => 'Super Admin',
    owner => 'Owner',
    admin => 'Admin',
    _ => 'User',
  };
}

class Col {
  static const users = 'users';
  static const hostels = 'hostels';
  static const rooms = 'rooms';
  static const applications = 'applications';
  static const flags = 'flags';
}

class AppStatus {
  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';
  static const checkedOut = 'checked_out';
}
