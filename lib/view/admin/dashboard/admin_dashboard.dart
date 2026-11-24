import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_sidebar.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selectedIndex = 0;

  final List<SidebarItem> sidebarItems = [
    SidebarItem(
      title: 'Dashboard',
      icon: Icons.dashboard_outlined,
      onTap: () {},
    ),
    SidebarItem(title: 'Students', icon: Icons.people_outline, onTap: () {}),
    SidebarItem(
      title: 'Rooms',
      icon: Icons.meeting_room_outlined,
      onTap: () {},
    ),
    SidebarItem(
      title: 'Applications',
      icon: Icons.description_outlined,
      onTap: () {},
    ),
    SidebarItem(title: 'Payments', icon: Icons.payments_outlined, onTap: () {}),
    SidebarItem(
      title: 'Complaints',
      icon: Icons.support_agent_outlined,
      onTap: () {},
    ),
  ];

  final List<Map<String, dynamic>> statistics = [
    {
      'title': 'Total Students',
      'value': '248',
      'icon': Icons.people_outline,
      'color': Color(0xFF2563EB),
    },
    {
      'title': 'Total Rooms',
      'value': '120',
      'icon': Icons.meeting_room_outlined,
      'color': Color(0xFF7C3AED),
    },
    {
      'title': 'Available Rooms',
      'value': '32',
      'icon': Icons.bed_outlined,
      'color': Color(0xFF16A34A),
    },
    {
      'title': 'Pending Applications',
      'value': '18',
      'icon': Icons.pending_actions_outlined,
      'color': Color(0xFFF59E0B),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          AppSidebar(
            appName: 'HMS',
            userName: 'Admin',
            userRole: 'Hostel Administrator',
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
                const AppHeader(
                  title: 'Admin Dashboard',
                  subtitle: 'Welcome back! Here is your hostel overview.',
                  userName: 'Admin',
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Overview',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 20),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            int columns = constraints.maxWidth > 900
                                ? 4
                                : constraints.maxWidth > 550
                                ? 2
                                : 1;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: statistics.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 18,
                                    childAspectRatio: 1.8,
                                  ),
                              itemBuilder: (context, index) {
                                final item = statistics[index];

                                return _StatCard(
                                  title: item['title'],
                                  value: item['value'],
                                  icon: item['icon'],
                                  color: item['color'],
                                );
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 35),

                        const Text(
                          'Recent Applications',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildApplicationsTable(),

                        const SizedBox(height: 30),

                        const Text(
                          'Recent Complaints',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildComplaintCard(
                          'Room maintenance request',
                          'Ali Ahmed',
                          'Pending',
                          AppColors.warning,
                        ),

                        _buildComplaintCard(
                          'Water supply issue',
                          'Muhammad Hassan',
                          'Resolved',
                          AppColors.success,
                        ),
                      ],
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

  Widget _buildApplicationsTable() {
    final applications = [
      ['Ali Ahmed', 'Room A-12', 'Pending'],
      ['Hassan Raza', 'Room B-05', 'Approved'],
      ['Usman Khan', 'Room C-08', 'Pending'],
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Student Name')),
            DataColumn(label: Text('Room')),
            DataColumn(label: Text('Status')),
          ],
          rows: applications.map((application) {
            return DataRow(
              cells: [
                DataCell(Text(application[0])),
                DataCell(Text(application[1])),
                DataCell(
                  Text(
                    application[2],
                    style: TextStyle(
                      color: application[2] == 'Approved'
                          ? AppColors.success
                          : AppColors.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildComplaintCard(
    String title,
    String student,
    String status,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.report_problem_outlined,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  student,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            status,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
