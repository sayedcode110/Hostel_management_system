import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_sidebar.dart';

import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  int selectedIndex = 0;

  final List<SidebarItem> sidebarItems = [
    SidebarItem(
      title: 'Dashboard',
      icon: Icons.dashboard_outlined,
      onTap: () {
        Get.offNamed(AppRoutes.superAdminDashboard);
      },
    ),
    SidebarItem(
      title: 'Hostels',
      icon: Icons.apartment_outlined,
      onTap: () {
        Get.offNamed(AppRoutes.hostels);
      },
    ),
    SidebarItem(
      title: 'Owners',
      icon: Icons.people_outline,
      onTap: () {
        Get.offNamed(AppRoutes.owners);
      },
    ),
    SidebarItem(
      title: 'Admins',
      icon: Icons.manage_accounts_outlined,
      onTap: () {
        Get.offNamed(AppRoutes.admins);
      },
    ),
  ];

  final List<Map<String, dynamic>> statistics = [
    {
      'title': 'Total Hostels',
      'value': '48',
      'icon': Icons.apartment_outlined,
      'color': Color(0xFF2563EB),
      'change': '+8 this month',
    },
    {
      'title': 'Total Owners',
      'value': '36',
      'icon': Icons.people_outline,
      'color': Color(0xFF7C3AED),
      'change': '+5 this month',
    },
    {
      'title': 'Total Admins',
      'value': '72',
      'icon': Icons.manage_accounts_outlined,
      'color': Color(0xFF0891B2),
      'change': '+12 this month',
    },
    {
      'title': 'Total Students',
      'value': '2,450',
      'icon': Icons.school_outlined,
      'color': Color(0xFF16A34A),
      'change': '+180 this month',
    },
  ];

  final List<Map<String, String>> recentHostels = [
    {
      'name': 'Al Madina Boys Hostel',
      'owner': 'Ahmed Ali',
      'location': 'Hyderabad',
      'date': '24 Nov 2026',
      'status': 'Approved',
    },
    {
      'name': 'City Student Hostel',
      'owner': 'Usman Khan',
      'location': 'Karachi',
      'date': '23 Nov 2026',
      'status': 'Pending',
    },
    {
      'name': 'Royal Girls Hostel',
      'owner': 'Sara Ahmed',
      'location': 'Sukkur',
      'date': '22 Nov 2026',
      'status': 'Approved',
    },
    {
      'name': 'Student Residence',
      'owner': 'Bilal Hussain',
      'location': 'Nawabshah',
      'date': '21 Nov 2026',
      'status': 'Pending',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeCard(),
          const SizedBox(height: 28),
          const Text(
            'Platform Overview',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          _buildStatistics(),
          const SizedBox(height: 30),
          _buildHostelRegistrations(),
          const SizedBox(height: 25),
          _buildRecentActivities(),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to HMS Control Center',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Manage hostels, owners, administrators and students from one place.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 1000
            ? 4
            : constraints.maxWidth > 600
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: statistics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.8,
          ),
          itemBuilder: (context, index) {
            final item = statistics[index];

            return _StatCard(
              title: item['title'],
              value: item['value'],
              icon: item['icon'],
              color: item['color'],
              change: item['change'],
            );
          },
        );
      },
    );
  }

  Widget _buildHostelRegistrations() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Hostel Registrations',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.background),
              columns: const [
                DataColumn(label: Text('Hostel Name')),
                DataColumn(label: Text('Owner')),
                DataColumn(label: Text('Location')),
                DataColumn(label: Text('Registration Date')),
                DataColumn(label: Text('Status')),
              ],
              rows: recentHostels.map((hostel) {
                return DataRow(
                  cells: [
                    DataCell(Text(hostel['name']!)),
                    DataCell(Text(hostel['owner']!)),
                    DataCell(Text(hostel['location']!)),
                    DataCell(Text(hostel['date']!)),
                    DataCell(_StatusBadge(status: hostel['status']!)),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivities() {
    final activities = [
      {
        'title': 'New hostel registered',
        'subtitle': 'Al Madina Boys Hostel registered',
        'time': '10 minutes ago',
        'icon': Icons.apartment_outlined,
        'color': AppColors.primary,
      },
      {
        'title': 'New owner account created',
        'subtitle': 'Ahmed Ali joined the platform',
        'time': '1 hour ago',
        'icon': Icons.person_add_alt_1_outlined,
        'color': AppColors.success,
      },
      {
        'title': 'Hostel approval pending',
        'subtitle': 'City Student Hostel needs review',
        'time': '3 hours ago',
        'icon': Icons.pending_actions_outlined,
        'color': AppColors.warning,
      },
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Activities',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          ...activities.map((activity) {
            final color = activity['color'] as Color;

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(activity['icon'] as IconData, color: color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          activity['title'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          activity['subtitle'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    activity['time'] as String,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),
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
  final String change;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.change,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 27),
              Icon(Icons.trending_up, color: AppColors.success, size: 20),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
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
          Text(
            change,
            style: const TextStyle(fontSize: 11, color: AppColors.success),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isApproved = status == 'Approved';
    final color = isApproved ? AppColors.success : AppColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
