import 'package:get/get.dart';
import 'package:hostels_management_system/view/auth/forgot_password_screen.dart';
import 'package:hostels_management_system/view/auth/login_screen.dart';

import '../../view/owner/layout/owner_layout.dart';
import '../../view/super_admin/layout/super_admin_layout.dart';
import '../../view/super_admin/dashboard/super_admin_dashboard.dart';
import '../../view/super_admin/hostels/all_hostels_screen.dart';
import '../../view/super_admin/owners/owners_screen.dart';
import '../../view/owner/dashboard/owner_dashboard.dart';
import '../../view/super_admin/admins/admins_screen.dart';
import '../../view/admin/dashboard/admin_dashboard.dart';

class AppRoutes {
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String superAdminLayout = '/super-admin-layout';
  static const String superAdminDashboard = '/super-admin-dashboard';
  static const String hostels = '/hostels';
  static const String adminDashboard = '/admin-dashboard';
  static const String owners = '/owners';
  static const String admins = '/admins';
  static const String ownerDashboard = '/ownerDashboard';
  static const String ownerLayout = '/owner-layout';

  static final List<GetPage> pages = [
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: forgotPassword, page: () => const ForgotPasswordScreen()),
    GetPage(name: superAdminDashboard, page: () => const SuperAdminDashboard()),
    GetPage(name: hostels, page: () => const AllHostelsScreen()),
    GetPage(name: owners, page: () => const OwnersScreen()),
    GetPage(name: admins, page: () => const AdminsScreen()),
    GetPage(name: adminDashboard, page: () => const AdminDashboard()),
    GetPage(name: superAdminLayout, page: () => const SuperAdminLayout()),
    GetPage(name: ownerDashboard, page: () => const OwnerLayout()),
    GetPage(name: ownerLayout, page: () => const OwnerLayout()),
    GetPage(name: ownerDashboard, page: () => const OwnerDashboard()),
    GetPage(name: ownerLayout, page: () => const OwnerLayout()),
  ];
}
