import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_sidebar.dart';
import '../../../core/widgets/app_header.dart';

import '../dashboard/super_admin_dashboard.dart';
import '../hostels/all_hostels_screen.dart';
import '../owners/owners_screen.dart';
import '../admins/admins_screen.dart';
import '../users/users_screen.dart';
import '../reports/system_reports_screen.dart';
import '../audit_logs/audit_logs_screen.dart';
import '../notifications/notifications_screen.dart';
import '../settings/system_settings_screen.dart';

class SuperAdminLayout extends StatefulWidget {
  const SuperAdminLayout({super.key});

  @override
  State<SuperAdminLayout> createState() => _SuperAdminLayoutState();
}

class _SuperAdminLayoutState extends State<SuperAdminLayout> {
  int selectedIndex = 0;

  final List<String> titles = [
    'Dashboard',
    'All Hostels',
    'All Owners',
    'Platform Admins',
    'All Users',
    'System Reports',
    'Audit Logs',
    'Notifications',
    'System Settings',
  ];

  final List<IconData> icons = [
    Icons.dashboard_outlined,
    Icons.apartment_outlined,
    Icons.people_outline,
    Icons.admin_panel_settings_outlined,
    Icons.person_search_outlined,
    Icons.bar_chart_outlined,
    Icons.history_outlined,
    Icons.notifications_outlined,
    Icons.settings_outlined,
  ];

  Widget _getSelectedScreen() {
    switch (selectedIndex) {
      case 0:
        return const SuperAdminDashboard();
      case 1:
        return const AllHostelsScreen();
      case 2:
        return const OwnersScreen();
      case 3:
        return const AdminsScreen();
      case 4:
        return const UsersScreen();
      case 5:
        return const SystemReportsScreen();
      case 6:
        return const AuditLogsScreen();
      case 7:
        return const NotificationsScreen();
      case 8:
        return const SystemSettingsScreen();
      default:
        return const SuperAdminDashboard();
    }
  }

  void _selectPage(int index) {
    if (index < 0 || index >= titles.length) return;
    if (selectedIndex == index) return;

    setState(() {
      selectedIndex = index;
    });
  }

  void _selectMobilePage(int index) {
    _selectPage(index);
    Navigator.of(context).pop();
  }

  Widget _buildSidebar({bool isMobile = false}) {
    return AppSidebar(
      appName: 'HM System',
      userName: 'Super Admin',
      userRole: 'Super Admin',
      items: List.generate(
        titles.length,
        (index) => SidebarItem(
          title: titles[index],
          icon: icons[index],
          onTap: () {
            if (isMobile) {
              _selectMobilePage(index);
            } else {
              _selectPage(index);
            }
          },
        ),
      ),
      selectedIndex: selectedIndex,
      onItemSelected: isMobile ? _selectMobilePage : _selectPage,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 850;

        if (!isMobile) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Row(
              children: [
                _buildSidebar(),
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: AppColors.border,
                ),
                Expanded(
                  child: Column(
                    children: [
                      AppHeader(
                        title: titles[selectedIndex],
                        subtitle: 'Manage your hostel system',
                        userName: 'Super Admin',
                        showProfile: false,
                        showLogout: false,
                      ),
                      Expanded(child: _getSelectedScreen()),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          drawer: Drawer(
            width: 280,
            backgroundColor: AppColors.surface,
            child: SafeArea(child: _buildSidebar(isMobile: true)),
          ),
          body: Column(
            children: [
              Row(
                children: [
                  Builder(
                    builder: (context) {
                      return IconButton(
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                        },
                        icon: const Icon(Icons.menu_rounded),
                        tooltip: 'Open menu',
                      );
                    },
                  ),
                  Expanded(
                    child: AppHeader(
                      title: titles[selectedIndex],
                      userName: 'Super Admin',
                      showProfile: false,
                      showLogout: false,
                    ),
                  ),
                ],
              ),
              Expanded(child: _getSelectedScreen()),
            ],
          ),
        );
      },
    );
  }
}
