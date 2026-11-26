import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/constants/app_strings.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final authController = AuthController();

  final initialRoute = await authController.getInitialRoute();

  Get.put(authController);

  runApp(HostelManagementApp(initialRoute: initialRoute));
}

class HostelManagementApp extends StatelessWidget {
  final String initialRoute;

  const HostelManagementApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppStrings.appName,
      theme: AppTheme.lightTheme,
<<<<<<< HEAD
      initialRoute: initialRoute,
=======
      initialRoute: AppRoutes.ownerLayout, // was superAdminLayout
>>>>>>> bc0d0c2 (Add owner hostel room and student management)
      getPages: AppRoutes.pages,
    );
  }
}
