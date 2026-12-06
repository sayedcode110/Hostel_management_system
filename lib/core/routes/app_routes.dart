import 'package:get/get.dart';

// Authentication
import '../../view/auth/forgot_password_screen.dart';
import '../../view/auth/login_screen.dart';

// Admin
import '../../view/admin/dashboard/admin_dashboard.dart';
import '../../view/admin/students/students_screen.dart';
import '../../view/admin/rooms/rooms_screen.dart';
import '../../view/admin/applications/applications_screen.dart';
import '../../view/admin/payments/payments_screen.dart';
import '../../view/admin/complaints/complaints_screen.dart';

// Owner
import '../../view/owner/layout/owner_layout.dart';
import '../../view/owner/dashboard/owner_dashboard.dart';

// Super Admin
import '../../view/super_admin/layout/super_admin_layout.dart';
import '../../view/super_admin/dashboard/super_admin_dashboard.dart';
import '../../view/super_admin/hostels/all_hostels_screen.dart';
import '../../view/super_admin/owners/owners_screen.dart';
import '../../view/super_admin/admins/admins_screen.dart';
import '../../view/super_admin/users/users_screen.dart';
import '../../view/super_admin/reports/system_reports_screen.dart';
import '../../view/super_admin/audit_logs/audit_logs_screen.dart';
import '../../view/super_admin/notifications/notifications_screen.dart';
import '../../view/super_admin/settings/system_settings_screen.dart';

class AppRoutes {
  // Authentication
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';

  // Super Admin
  static const String superAdminLayout = '/super-admin-layout';
  static const String superAdminDashboard = '/super-admin-dashboard';
  static const String hostels = '/hostels';
  static const String owners = '/owners';
  static const String admins = '/admins';
  static const String users = '/users';
  static const String reports = '/reports';
  static const String auditLogs = '/audit-logs';
  static const String notifications = '/notifications';
  static const String systemSettings = '/system-settings';

  // Hostel Admin
  static const String adminDashboard = '/admin-dashboard';
  static const String adminStudents = '/admin-students';
  static const String adminRooms = '/admin-rooms';
  static const String adminApplications = '/admin-applications';
  static const String adminPayments = '/admin-payments';
  static const String adminComplaints = '/admin-complaints';

  // Owner
  static const String ownerLayout = '/owner-layout';
  static const String ownerDashboard = '/owner-dashboard';

  static final List<GetPage> pages = [
    // Authentication
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: forgotPassword, page: () => const ForgotPasswordScreen()),

    // Super Admin
    GetPage(name: superAdminLayout, page: () => const SuperAdminLayout()),
    GetPage(name: superAdminDashboard, page: () => const SuperAdminDashboard()),
    GetPage(name: hostels, page: () => const AllHostelsScreen()),
    GetPage(name: owners, page: () => const OwnersScreen()),
    GetPage(name: admins, page: () => const AdminsScreen()),
    GetPage(name: users, page: () => const UsersScreen()),
    GetPage(name: reports, page: () => const SystemReportsScreen()),
    GetPage(name: auditLogs, page: () => const AuditLogsScreen()),
    GetPage(name: notifications, page: () => const NotificationsScreen()),
    GetPage(name: systemSettings, page: () => const SystemSettingsScreen()),

    // Hostel Admin
    GetPage(name: adminDashboard, page: () => const AdminDashboard()),
    GetPage(name: adminStudents, page: () => const StudentsScreen()),
    GetPage(name: adminRooms, page: () => const RoomsScreen()),
    GetPage(name: adminApplications, page: () => const ApplicationsScreen()),
    GetPage(name: adminPayments, page: () => const PaymentsScreen()),
    GetPage(name: adminComplaints, page: () => const ComplaintsScreen()),

    // Owner
    GetPage(name: ownerLayout, page: () => const OwnerLayout()),
    GetPage(name: ownerDashboard, page: () => const OwnerDashboard()),
  ];
}
