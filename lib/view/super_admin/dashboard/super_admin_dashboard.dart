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
        final columns = constraints.maxWidth > 800
            ? 3
            : constraints.maxWidth > 500
            ? 2
            : 1;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.8,
          children: [
            _liveStatCard(
              'Total Hostels',
              controller.totalHostels,
              Icons.apartment_outlined,
              const Color(0xFF2563EB),
            ),
            _liveStatCard(
              'Total Owners',
              controller.totalOwners,
              Icons.people_outline,
              const Color(0xFF7C3AED),
            ),
            _liveStatCard(
              'Total Admins',
              controller.totalAdmins,
              Icons.manage_accounts_outlined,
              const Color(0xFF0891B2),
            ),
          ],
        );
      },
    );
  }

  Widget _liveStatCard(
    String title,
    Stream<int> stream,
    IconData icon,
    Color color,
  ) {
    return StreamBuilder<int>(
      stream: stream,
      builder: (context, snapshot) {
        String value = 'Loading...';
        String change = 'Live from Firebase';

        if (snapshot.hasError) {
          value = 'Error';
          change = snapshot.error.toString();
          debugPrint('$title Firebase Error: ${snapshot.error}');
        } else if (snapshot.hasData) {
          value = snapshot.data.toString();
        }

        return _StatCard(
          title: title,
          value: value,
          icon: icon,
          color: color,
          change: change,
        );
      },
    );
  }

  Widget _buildHostelRegistrations() {
    return _buildEmptySection(
      title: 'Recent Hostel Registrations',
      message: 'No hostel registrations available',
    );
  }

  Widget _buildRecentActivities() {
    return _buildEmptySection(
      title: 'Recent Activities',
      message: 'No recent activities available',
    );
  }

  Widget _buildEmptySection({required String title, required String message}) {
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 25),
          Center(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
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
              const Icon(Icons.trending_up, color: AppColors.success, size: 20),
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
