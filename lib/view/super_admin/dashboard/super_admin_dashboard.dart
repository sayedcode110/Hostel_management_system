import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:hostels_management_system/controllers/super_admin/super_admin_controller.dart';

import '../../../core/constants/app_colors.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  final SuperAdminController controller = Get.put(SuperAdminController());

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(
        MediaQuery.of(context).size.width < 600 ? 16 : 28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeSection(),
          const SizedBox(height: 28),

          const Text(
            'Platform Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),
          _buildStatistics(),

          const SizedBox(height: 28),
          _buildHostelRegistrations(),

          const SizedBox(height: 20),
          _buildRecentActivities(),
        ],
      ),
    );
  }

  // WELCOME SECTION
  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome to HMS Control Center',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Manage hostels, owners, administrators and users '
            'from one place.',
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // STATISTICS
  Widget _buildStatistics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 1000
            ? 3
            : width >= 650
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            mainAxisExtent: 155,
          ),
          itemBuilder: (context, index) {
            switch (index) {
              case 0:
                return _liveStatCard(
                  'Total Hostels',
                  controller.totalHostels,
                  Icons.apartment_outlined,
                  AppColors.primary,
                );

              case 1:
                return _liveStatCard(
                  'Total Owners',
                  controller.totalOwners,
                  Icons.people_outline,
                  const Color(0xFF7C3AED),
                );

              default:
                return _liveStatCard(
                  'Total Admins',
                  controller.totalAdmins,
                  Icons.manage_accounts_outlined,
                  AppColors.info,
                );
            }
          },
        );
      },
    );
  }

  // FIREBASE LIVE STAT CARD
  Widget _liveStatCard(
    String title,
    Stream<int> stream,
    IconData icon,
    Color color,
  ) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        String value = '...';
        String message = 'Live data';

        if (snapshot.hasError) {
          value = '--';
          message = 'Data unavailable';
          debugPrint('$title Firebase Error: ${snapshot.error}');
        } else if (snapshot.hasData) {
          value = snapshot.data.toString();
          message = 'Updated in real time';
        }

        return _StatCard(
          title: title,
          value: value,
          icon: icon,
          color: color,
          message: message,
        );
      },
    );
  }

  // HOSTEL REGISTRATIONS
  Widget _buildHostelRegistrations() {
    return _buildEmptySection(
      title: 'Recent Hostel Registrations',
      icon: Icons.apartment_outlined,
      message: 'No recent hostel registrations',
      description: 'Newly registered hostels will appear here.',
    );
  }

  // RECENT ACTIVITIES
  Widget _buildRecentActivities() {
    return _buildEmptySection(
      title: 'Recent Activities',
      icon: Icons.history_rounded,
      message: 'No recent activities',
      description: 'System activities will appear here.',
    );
  }

  // EMPTY SECTION
  Widget _buildEmptySection({
    required String title,
    required IconData icon,
    required String message,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Icon(
                    icon,
                    size: 38,
                    color: AppColors.textSecondary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// STAT CARD
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String message;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),

              const Spacer(),

              const Icon(
                Icons.wifi_rounded,
                color: AppColors.success,
                size: 18,
              ),
            ],
          ),

          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),

          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
