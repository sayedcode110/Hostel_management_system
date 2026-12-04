import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hostels_management_system/controllers/auth_controller.dart';
import 'package:hostels_management_system/controllers/super_admin/super_admin_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/hero_banner.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  final SuperAdminController controller = Get.put(SuperAdminController());

  final AuthController authController = Get.find<AuthController>();

  final TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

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

          const SizedBox(height: 24),

          _buildEmailManagement(),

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

  // SECTION TITLE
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

  // SUPER ADMIN EMAIL MANAGEMENT
  Widget _buildEmailManagement() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.security_outlined,
                  color: AppColors.primary,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Super Admin Email Management',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Update your account email securely',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            decoration: InputDecoration(
              labelText: 'New Gmail Address',
              hintText: 'example@gmail.com',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 18),

          Obx(
            () => SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: authController.isLoading.value
                    ? null
                    : () async {
                        await authController.updateAdminEmail(
                          emailController.text,
                        );
                      },
                icon: const Icon(Icons.send_outlined),
                label: Text(
                  authController.isLoading.value
                      ? 'Please wait...'
                      : 'Send Verification Email',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Obx(
            () => SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: authController.isLoading.value
                    ? null
                    : () async {
                        await authController.syncAdminEmailAfterVerification();
                      },
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Verify & Sync Email'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'First send the verification link. Verify your new Gmail inbox, '
            'then return here and press Verify & Sync Email.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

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
          itemCount: 5,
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
                  'Active Hostels',
                  controller.activeHostels,
                  Icons.check_circle_outline,
                  AppColors.success,
                );

              case 2:
                return _liveStatCard(
                  'Total Owners',
                  controller.totalOwners,
                  Icons.people_outline,
                  AppColors.secondary,
                );

              case 3:
                return _liveStatCard(
                  'Active Owners',
                  controller.activeOwners,
                  Icons.verified_user_outlined,
                  AppColors.info,
                );

              default:
                return _liveStatCard(
                  'Total Residents',
                  controller.totalResidents,
                  Icons.people_alt_outlined,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Recent Hostel Registrations'),
        const SizedBox(height: 16),

        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: controller.recentHostels,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(30),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Text('Error loading hostels: ${snapshot.error}');
            }

            final docs = snapshot.data?.docs ?? [];

            return Column(
              children: docs.map((doc) {
                final data = doc.data();

                final name = data['name']?.toString() ?? 'Unnamed Hostel';
                final owner = data['ownerName']?.toString() ?? 'Not provided';
                final address = data['address']?.toString() ?? 'Not provided';
                final email = data['email']?.toString() ?? 'Not provided';
                final status = data['status']?.toString() ?? 'Pending';

                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: AppDecor.card(radius: 14),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.apartment_outlined,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Owner: $owner'),
                            Text('Address: $address'),
                            Text('Email: $email'),
                            Text('Status: $status'),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // RECENT ACTIVITIES
  Widget _buildRecentActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Recent Activities'),
        const SizedBox(height: 16),

        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: controller.recentActivities,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Text('Error loading activities: ${snapshot.error}');
            }

            final docs = snapshot.data?.docs ?? [];

            return Column(
              children: docs.map((doc) {
                final data = doc.data();

                final action = data['action']?.toString() ?? 'Activity';
                final description = data['description']?.toString() ?? '';
                final performedBy =
                    data['performedBy']?.toString() ?? 'Unknown';

                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: AppDecor.card(radius: 14),
                  child: Material(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(
                          Icons.history_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      title: Text(
                        action,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (description.isNotEmpty) Text(description),
                          Text('By: $performedBy'),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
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
