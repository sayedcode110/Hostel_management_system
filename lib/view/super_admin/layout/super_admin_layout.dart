import 'package:flutter/material.dart';

import '../../../core/widgets/app_sidebar.dart';
import '../../../core/widgets/app_header.dart';

import '../dashboard/super_admin_dashboard.dart';
import '../hostels/hostels_screen.dart';
import '../owners/owners_screen.dart';
import '../admins/admins_screen.dart';

class SuperAdminLayout extends StatefulWidget {
  const SuperAdminLayout({super.key});

  @override
  State<SuperAdminLayout> createState() => _SuperAdminLayoutState();
}

class _SuperAdminLayoutState extends State<SuperAdminLayout> {
  int selectedIndex = 0;

  final List<String> titles = [
    'Dashboard',
    'Hostels',
    'Owners',
    'Admins',
    'Reports',
  ];

  final List<IconData> icons = [
    Icons.dashboard_outlined,
    Icons.apartment_outlined,
    Icons.people_outline,
    Icons.manage_accounts_outlined,
    Icons.bar_chart_outlined,
  ];

  Widget _getSelectedScreen() {
    switch (selectedIndex) {
      case 0:
        return Column(
          children: [
            const AppHeader(
              title: 'Dashboard',
              subtitle: 'Manage your hostel system',
              userName: 'Super Admin',
            ),
            const Expanded(child: SuperAdminDashboard()),
          ],
        );

      case 1:
        return const HostelsScreen();

      case 2:
        return const OwnersScreen();

      case 3:
        return const AdminsScreen();

      case 4:
        return const Center(
          child: Text(
            'Reports module coming soon',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
        );

      default:
        return const SuperAdminDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sidebarItems = List.generate(
      titles.length,
      (index) => SidebarItem(
        title: titles[index],
        icon: icons[index],
        onTap: () {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );

    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            appName: 'HM System',
            userName: 'Super Admin',
            userRole: 'Super Admin',
            items: sidebarItems,
            selectedIndex: selectedIndex,
            onItemSelected: (index) {
              setState(() {
                selectedIndex = index;
              });
            },
          ),
          Expanded(child: _getSelectedScreen()),
        ],
      ),
    );
  }
}
