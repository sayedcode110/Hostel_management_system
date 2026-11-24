import 'package:flutter/material.dart';

import '../../../core/widgets/app_sidebar.dart';
import '../../../core/widgets/app_header.dart';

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

  @override
  Widget build(BuildContext context) {
    final List<SidebarItem> sidebarItems = List.generate(
      titles.length,
      (index) =>
          SidebarItem(title: titles[index], icon: icons[index], onTap: () {}),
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
          Expanded(
            child: Column(
              children: [
                AppHeader(
                  title: titles[selectedIndex],
                  subtitle: 'Manage your hostel system',
                  userName: 'Super Admin',
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      '${titles[selectedIndex]} Screen',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
