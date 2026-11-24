import 'package:get/get.dart';

import '../../view/auth/login_screen.dart';
import '../../view/auth/signup_screen.dart';
import '../../view/auth/forgot_password_screen.dart';
import '../../view/super_admin/layout/super_admin_layout.dart';
import '../../view/super_admin/dashboard/super_admin_dashboard.dart';
import '../../view/super_admin/hostels/hostels_screen.dart';
import '../../view/super_admin/owners/owners_screen.dart';
import '../../view/super_admin/admins/admins_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String signup = '/signup';
  static const String forgotPassword = '/forgot-password';
  static const String superAdminLayout = '/super-admin-layout';
  static const String superAdminDashboard = '/super-admin-dashboard';
  static const String hostels = '/hostels';
  static const String owners = '/owners';
  static const String admins = '/admins';

  static final List<GetPage> pages = [
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: signup, page: () => const SignupScreen()),
    GetPage(name: forgotPassword, page: () => const ForgotPasswordScreen()),
    GetPage(name: superAdminDashboard, page: () => const SuperAdminDashboard()),
    GetPage(name: hostels, page: () => const HostelsScreen()),
    GetPage(name: owners, page: () => const OwnersScreen()),
    GetPage(name: admins, page: () => const AdminsScreen()),
    GetPage(name: superAdminLayout, page: () => const SuperAdminLayout()),
  ];
}
