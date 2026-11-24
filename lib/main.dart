import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/theme/app_theme.dart';
import 'view/auth/login_screen.dart';
import 'view/super_admin/super_admin_dashboard.dart';
import 'view/owner/owner_dashboard.dart';
import 'view/admin/admin_dashboard.dart';
import 'view/user/user_dashboard.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HostelManagementApp());
}

class HostelManagementApp extends StatelessWidget {
  const HostelManagementApp({super.key});

  @override
  Widget build(BuildContext context) => GetMaterialApp(
    title: 'HostelPro - Management System',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    initialRoute: '/',
    getPages: [
      GetPage(name: '/', page: () => const LoginScreen()),
      GetPage(name: '/super-admin', page: () => const SuperAdminDashboard()),
      GetPage(name: '/owner', page: () => const OwnerDashboard()),
      GetPage(name: '/admin', page: () => const AdminDashboard()),
      GetPage(name: '/user', page: () => const UserDashboard()),
    ],
  );
}
