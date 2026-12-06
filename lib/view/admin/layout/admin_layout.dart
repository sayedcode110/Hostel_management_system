import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_sidebar.dart';

class AdminLayout extends StatelessWidget {
  final Widget child;
  final int selectedIndex;
  final String title;
  final String subtitle;
  final String userName;
  final String hostelName;

  const AdminLayout({
    super.key,
    required this.child,
    required this.selectedIndex,
    required this.title,
    required this.subtitle,
    required this.userName,
    required this.hostelName,
  });

  static const List<String> _routes = [
    AppRoutes.adminDashboard,
    AppRoutes.adminStudents,
    AppRoutes.adminRooms,
    AppRoutes.adminApplications,
    AppRoutes.adminPayments,
    AppRoutes.adminComplaints,
  ];

  static const List<String> _titles = [
    'Dashboard',
    'Students',
    'Rooms',
    'Applications',
    'Payments',
    'Complaints',
  ];

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.people_outline,
    Icons.meeting_room_outlined,
    Icons.description_outlined,
    Icons.payments_outlined,
    Icons.support_agent_outlined,
  ];

  void _navigate(int index) {
    if (index < 0 || index >= _routes.length) return;

    if (index != selectedIndex) {
      Get.offNamed(_routes[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = List.generate(
      _titles.length,
      (index) =>
          SidebarItem(title: _titles[index], icon: _icons[index], onTap: () {}),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          AppSidebar(
            appName: 'HMS',
            userName: userName.isEmpty ? 'Admin' : userName,
            userRole: 'Hostel Admin',
            items: items,
            selectedIndex: selectedIndex,
            onItemSelected: _navigate,
          ),
          Expanded(
            child: Column(
              children: [
                AppHeader(
                  title: title,
                  subtitle: subtitle,
                  userName: userName.isEmpty ? 'Admin' : userName,
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
