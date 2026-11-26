import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_sidebar.dart';
import '../dashboard/owner_dashboard.dart';
import '../dashboard/owner_reports_screen.dart';
import '../hostel_info/hostel_info_screen.dart';
import '../rooms/owner_rooms_screen.dart';
import '../students/owner_students_screen.dart';

/// Hostel Owner panel.
/// The owner sees and manages ONLY their own hostel.
class OwnerLayout extends StatefulWidget {
  const OwnerLayout({super.key});

  @override
  State<OwnerLayout> createState() => _OwnerLayoutState();
}

class _OwnerLayoutState extends State<OwnerLayout> {
  int selectedIndex = 0;

  static const List<String> _titles = [
    'Dashboard',
    'Hostel Information',
    'Students',
    'Rooms',
    'Reports',
  ];

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.apartment_outlined,
    Icons.people_outline,
    Icons.meeting_room_outlined,
    Icons.bar_chart_outlined,
  ];

  // Same order as the titles above.
  static const List<Widget> _pages = [
    OwnerDashboard(),
    HostelInfoScreen(),
    OwnerStudentsScreen(),
    OwnerRoomsScreen(),
    OwnerReportsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final List<SidebarItem> sidebarItems = List.generate(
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
            userName: 'Hostel Owner',
            userRole: 'Owner',
            items: sidebarItems,
            selectedIndex: selectedIndex,
            onItemSelected: (index) => setState(() => selectedIndex = index),
          ),
          Expanded(
            child: IndexedStack(index: selectedIndex, children: _pages),
          ),
        ],
      ),
    );
  }
}
