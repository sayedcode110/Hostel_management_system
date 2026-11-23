import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:hostels_management_system/utils/app_theme.dart';
import 'package:hostels_management_system/view/admin_panel/super_admin_dashboard.dart'; // Naya Dashboard
import 'package:hostels_management_system/view/auth/login_screen.dart';
import 'package:hostels_management_system/view/auth/signup_screen.dart';
import 'package:hostels_management_system/view/auth/splash_screen.dart';
import 'package:hostels_management_system/view/home/owner_home.dart';
import 'package:hostels_management_system/view/home/add_hostel_screen.dart';
import 'package:hostels_management_system/view/home/add_room_screen.dart';
import 'package:hostels_management_system/controllers/auth_controller.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  Get.put(AuthController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Hostel Management System',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/signup', page: () => const SignupScreen()),

        // SIRF YAHAN SuperAdminDashboard HAI
        GetPage(
          name: '/super_admin_home',
          page: () => const SuperAdminDashboard(),
        ),

        GetPage(name: '/owner_home', page: () => const OwnerHome()),
        GetPage(name: '/add_hostel', page: () => const AddHostelScreen()),
        GetPage(
          name: '/add_room',
          page: () {
            final hostelId = Get.arguments as String? ?? '';
            return AddRoomScreen(hostelId: hostelId);
          },
        ),
      ],
    );
  }
}
