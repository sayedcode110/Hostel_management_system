import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:hostels_management_system/controllers/super_admin/super_admin_controller.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/hero_banner.dart';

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
          const SizedBox(height: 32),

          _sectionTitle('Platform Overview'),

          const SizedBox(height: 18),
          _buildStatistics(),

          const SizedBox(height: 32),
          _buildHostelRegistrations(),

          const SizedBox(height: 24),
          _buildRecentActivities(),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  // WELCOME SECTION
  Widget _buildWelcomeSection() {
    return HeroBanner(
      eyebrow: HeroBanner.greeting(),
      title: 'Welcome to HMS Control Center',
      subtitle:
          'Manage hostels, owners, administrators and users from one place.',
      trailing: HeroBanner.datePill(),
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
            crossAxisSpacing: 18,
            mainAxisSpacing: 18,
            mainAxisExtent: 180,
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
                  AppColors.secondary,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(title),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: AppDecor.card(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 34, color: AppColors.primary),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.wifi_rounded,
                  color: AppColors.success,
                  size: 14,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.success,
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
