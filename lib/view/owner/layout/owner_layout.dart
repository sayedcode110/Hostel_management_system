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
  final HostelStore store = HostelStore.instance;
  int selectedIndex = 0;

  // Sidebar menu. Hostel Information is NOT here: it opens from the
  // profile photo / name at the top right of the header.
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

  // Same order as the titles above, plus Hostel Information at the end.
  static const List<Widget> _pages = [
    OwnerDashboard(),
    OwnerStudentsScreen(),
    OwnerRoomsScreen(),
    OwnerPaymentsScreen(),
    OwnerReportsScreen(),
    HostelInfoScreen(), // index = _titles.length
  ];

  /// Page index of Hostel Information (right after the menu items).
  int get _hostelInfoIndex => _titles.length;

  @override
  void initState() {
    super.initState();

    // AppHeader calls this when the owner taps the photo or name.
    OwnerNav.openHostelInfo = () {
      if (mounted) setState(() => selectedIndex = _hostelInfoIndex);
    };

    // Start listening to this owner's hostel data in Firestore.
    store.start().then((_) {
      // Debug print so you can verify in the console
      debugPrint('=== OWNER DEBUG ===');
      debugPrint('UID:        ${FirebaseAuth.instance.currentUser?.uid}');
      debugPrint('ownerName:  ${store.ownerName}');
      debugPrint('hostelId:   ${store.hostelId}');
      debugPrint('hostelName: ${store.hostelName}');
      debugPrint('error:      ${store.error}');
      debugPrint('===================');
    });
  }

  @override
  void dispose() {
    OwnerNav.openHostelInfo = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<SidebarItem> sidebarItems = List.generate(
      _titles.length,
      (index) => SidebarItem(
        title: _titles[index],
        icon: _icons[index],
        onTap: () => setState(() => selectedIndex = index),
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          ListenableBuilder(
            listenable: store,
            builder: (context, _) => AppSidebar(
              appName: 'Hostel Manager',
              userName: store.ownerName,
              userRole: 'Owner',
              items: sidebarItems,
              selectedIndex: selectedIndex,
              onItemSelected: (index) => setState(() => selectedIndex = index),
            ),
          ),
          Expanded(
            child: IndexedStack(index: selectedIndex, children: _pages),
          ),
        ],
      ),
    );
  }
}
