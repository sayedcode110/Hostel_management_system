import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hostels_management_system/controllers/auth_controller.dart';
import 'package:hostels_management_system/view/home/add_hostel_screen.dart';
import 'package:hostels_management_system/view/admin_panel/dashboard_home.dart'; // Import kiya
import 'package:hostels_management_system/view/admin_panel/all_hostels_screen.dart'; // Import kiya

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  int _selectedIndex = 0;

  final Color primaryDark = const Color(0xFF004D40);
  final Color primaryLight = const Color(0xFF00796B);
  final Color bgColor = const Color(0xFFF4F7FC);

  final List<Map<String, dynamic>> _menuItems = [
    {'title': 'Dashboard', 'icon': Icons.dashboard_rounded},
    {'title': 'Hostels', 'icon': Icons.apartment_rounded},
    {'title': 'Owners', 'icon': Icons.people_alt_rounded},
    {'title': 'Admins', 'icon': Icons.admin_panel_settings_rounded},
    {'title': 'Residents', 'icon': Icons.person_rounded},
    {'title': 'Applications', 'icon': Icons.assignment_rounded},
    {'title': 'Reports', 'icon': Icons.bar_chart_rounded},
    {'title': 'Audit Logs', 'icon': Icons.history_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: bgColor,
      body: Row(
        children: [
          // SIDEBAR
          Container(
            width: 260,
            color: primaryDark,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 30,
                    horizontal: 24,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.business_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Text(
                        'HMS Admin',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white12, height: 1),

                Expanded(
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: _menuItems.length,
                    itemBuilder: (context, index) {
                      bool isSelected = _selectedIndex == index;
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? primaryLight : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          leading: Icon(
                            _menuItems[index]['icon'],
                            color: isSelected ? Colors.white : Colors.white54,
                          ),
                          title: Text(
                            _menuItems[index]['title'],
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white54,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                          onTap: () => setState(() => _selectedIndex = index),
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Get.to(() => const AddHostelScreen()),
                      icon: const Icon(Icons.add_business_rounded, size: 18),
                      label: const Text(
                        'Add New Hostel',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: primaryDark,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ),

                const Divider(color: Colors.white12, height: 1),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, color: Color(0xFF004D40)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              authController.currentUser?.email ?? 'Admin',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Text(
                              'Super Admin',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: Colors.white70,
                          size: 20,
                        ),
                        color: Colors.white,
                        onSelected: (value) async {
                          if (value == 'logout') {
                            await authController.logout();
                            Get.offAllNamed('/login');
                          }
                        },
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'profile',
                                child: Text('My Profile'),
                              ),
                              const PopupMenuDivider(),
                              const PopupMenuItem<String>(
                                value: 'logout',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.logout,
                                      color: Colors.red,
                                      size: 18,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      'Logout',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // MAIN CONTENT
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 20,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _menuItems[_selectedIndex]['title'],
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: primaryDark,
                        ),
                      ),
                      const Row(
                        children: [
                          Icon(Icons.notifications_none, color: Colors.grey),
                          SizedBox(width: 20),
                          CircleAvatar(
                            backgroundColor: Color(0xFFB2DFDB),
                            child: Icon(Icons.person, color: Color(0xFF004D40)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: _getSelectedScreen(), // Ye function ab alag files ko call karega
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Yahan alag files ko call kiya gaya hai
  Widget _getSelectedScreen() {
    switch (_selectedIndex) {
      case 0:
        return const DashboardHome(); // Dashboard ki file
      case 1:
        return const AllHostelsScreen(); // Hostels ki file
      default:
        return const Center(
          child: Text(
            'Coming Soon...',
            style: TextStyle(fontSize: 22, color: Colors.grey),
          ),
        );
    }
  }
}
