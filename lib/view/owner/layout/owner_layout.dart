import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart'; // OwnerNav lives here
import '../../../core/widgets/app_sidebar.dart';
import '../dashboard/owner_dashboard.dart';
import '../dashboard/owner_payments_screen.dart';
import '../dashboard/owner_reports_screen.dart';
import '../hostel_info/hostel_info_screen.dart';
import '../manage_admins_page.dart';
import '../rooms/owner_rooms_screen.dart';
import '../students/owner_students_screen.dart';

/// Hostel panel used by BOTH the owner and the hostel admins.
/// Everyone sees ONLY their own hostel. The role decides which menu items
/// and buttons are available.
class OwnerLayout extends StatefulWidget {
  const OwnerLayout({super.key});

  @override
  State<OwnerLayout> createState() => _OwnerLayoutState();
}

class _OwnerLayoutState extends State<OwnerLayout> {
  final HostelStore store = HostelStore.instance;
  int selectedIndex = 0;

  // Menu items shown to everyone.
  static const List<String> _titles = [
    'Dashboard',
    'Students',
    'Rooms',
    'Payments',
    'Reports',
  ];

  static const List<IconData> _icons = [
    Icons.dashboard_outlined,
    Icons.people_outline,
    Icons.meeting_room_outlined,
    Icons.payments_outlined,
    Icons.bar_chart_outlined,
  ];

  // Page order:
  //   0-4  menu pages (same order as _titles)
  //   5    Hostel Admins  (owner only, menu item)
  //   6    Hostel Information (opened from the Edit info button, owner only)
  static const List<Widget> _pages = [
    OwnerDashboard(),
    OwnerStudentsScreen(),
    OwnerRoomsScreen(),
    OwnerPaymentsScreen(),
    OwnerReportsScreen(),
    ManageAdminsPage(),
    HostelInfoScreen(),
  ];

  int get _adminsIndex => _titles.length; // 5
  int get _hostelInfoIndex => _titles.length + 1; // 6

  @override
  void initState() {
    super.initState();

    // Edit info / header photo tap. Only the owner may open Hostel Information.
    OwnerNav.openHostelInfo = () {
      if (!mounted || !store.canEditHostelInfo) return;
      setState(() => selectedIndex = _hostelInfoIndex);
    };

    // Start listening to this hostel's data in Firestore.
    store.start().then((_) {
      debugPrint('=== HOSTEL DEBUG ===');
      debugPrint('UID:        ${FirebaseAuth.instance.currentUser?.uid}');
      debugPrint('name:       ${store.ownerName}');
      debugPrint('role:       ${store.role}');
      debugPrint('hostelId:   ${store.hostelId}');
      debugPrint('hostelName: ${store.hostelName}');
      debugPrint('error:      ${store.error}');
      debugPrint('====================');
    });
  }

  @override
  void dispose() {
    OwnerNav.openHostelInfo = null;
    super.dispose();
  }

  /// Menu items for the current role.
  List<SidebarItem> _buildItems() {
    final items = <SidebarItem>[
      for (var i = 0; i < _titles.length; i++)
        SidebarItem(
          title: _titles[i],
          icon: _icons[i],
          onTap: () => setState(() => selectedIndex = i),
        ),
    ];

    // Owner only, always LAST so the other indexes never shift.
    if (store.canManageAdmins) {
      items.add(
        SidebarItem(
          title: 'Hostel Admins',
          icon: Icons.admin_panel_settings_outlined,
          onTap: () => setState(() => selectedIndex = _adminsIndex),
        ),
      );
    }
    return items;
  }

  /// Never show a page the current role is not allowed to see.
  int get _safeIndex {
    if (selectedIndex == _adminsIndex && !store.canManageAdmins) return 0;
    if (selectedIndex == _hostelInfoIndex && !store.canEditHostelInfo) {
      return 0;
    }
    return selectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final items = _buildItems();
          final index = _safeIndex;

          return Row(
            children: [
              AppSidebar(
                appName: store.hostelName.isEmpty
                    ? 'Hostel Manager'
                    : store.hostelName,
                userName: store.ownerName,
                userRole: store.roleLabel,
                items: items,
                selectedIndex: index,
                // The menu is built per role, so the tapped index is always
                // a valid page index (admins item is last in both lists).
                onItemSelected: (i) => setState(() => selectedIndex = i),
                profileSelected: index == _hostelInfoIndex,
              ),
              Expanded(
                child: IndexedStack(index: index, children: _pages),
              ),
            ],
          );
        },
      ),
    );
  }
}
