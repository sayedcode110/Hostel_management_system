import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/hero_banner.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController searchController = TextEditingController();

  String search = '';
  String roleFilter = 'all';
  String statusFilter = 'all';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    String? label,
    String? hint,
    IconData? icon,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: AppColors.fieldFill,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.5),
    );
  }

  // Update user status
  Future<void> updateStatus(String uid, String status) async {
    try {
      await firestore.collection('users').doc(uid).update({'status': status});

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('User status updated to $status')));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // Show user details popup
  void showUserDetails(
    BuildContext context,
    Map<String, dynamic> data,
    String uid,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'User Details',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              detailRow('Name', data['name'] ?? 'Unknown'),
              detailRow('Email', data['email'] ?? 'No email'),
              detailRow('Role', data['role'] ?? 'Unknown'),
              detailRow('Status', data['status'] ?? 'active'),
              detailRow('UID', uid),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Detail row widget
  Widget detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          SelectableText(
            value.toString(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          final allDocs = snapshot.data?.docs ?? [];

          int activeCount = 0;
          for (final d in allDocs) {
            final data = d.data() as Map<String, dynamic>;
            final s = (data['status'] ?? 'active').toString().toLowerCase();
            if (s == 'active') activeCount++;
          }

          final docs = allDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final name = (data['name'] ?? '').toString().toLowerCase();
            final email = (data['email'] ?? '').toString().toLowerCase();
            final role = (data['role'] ?? '').toString().toLowerCase();
            final status = (data['status'] ?? 'active')
                .toString()
                .toLowerCase();

            final matchesSearch =
                name.contains(search) || email.contains(search);
            final matchesRole = roleFilter == 'all' || role == roleFilter;
            final matchesStatus =
                statusFilter == 'all' || status == statusFilter;

            return matchesSearch && matchesRole && matchesStatus;
          }).toList();

          Widget content;
          if (snapshot.hasError) {
            content = _emptyState('Error: ${snapshot.error}');
          } else if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            content = const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: CircularProgressIndicator()),
            );
          } else if (docs.isEmpty) {
            content = _emptyState('No users found');
          } else {
            content = Column(
              children: docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _userTile(doc.id, data);
              }).toList(),
            );
          }

          // REMOVED AppHeader from here
          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroBanner(
                  eyebrow: 'User management',
                  title: 'Platform Users',
                  subtitle: 'View and manage platform user accounts.',
                  stats: [
                    HeroStat('${allDocs.length}', 'Total'),
                    HeroStat('$activeCount', 'Active'),
                    HeroStat('${allDocs.length - activeCount}', 'Disabled'),
                  ],
                ),
                const SizedBox(height: 24),

                // Search + filters
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: AppDecor.card(radius: 18),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SizedBox(
                        width: isMobile ? double.infinity : 320,
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              search = value.trim().toLowerCase();
                            });
                          },
                          decoration: _inputDecoration(
                            hint: 'Search by name or email',
                            icon: Icons.search,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 180,
                        child: DropdownButtonFormField<String>(
                          initialValue: roleFilter,
                          decoration: _inputDecoration(label: 'Role'),
                          items: const [
                            DropdownMenuItem(
                              value: 'all',
                              child: Text('All Roles'),
                            ),
                            DropdownMenuItem(
                              value: 'super_admin',
                              child: Text('Super Admin'),
                            ),
                            DropdownMenuItem(
                              value: 'owner',
                              child: Text('Owner'),
                            ),
                            DropdownMenuItem(
                              value: 'admin',
                              child: Text('Admin'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              roleFilter = value;
                            });
                          },
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 180,
                        child: DropdownButtonFormField<String>(
                          initialValue: statusFilter,
                          decoration: _inputDecoration(label: 'Status'),
                          items: const [
                            DropdownMenuItem(
                              value: 'all',
                              child: Text('All Status'),
                            ),
                            DropdownMenuItem(
                              value: 'active',
                              child: Text('Active'),
                            ),
                            DropdownMenuItem(
                              value: 'disabled',
                              child: Text('Disabled'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              statusFilter = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                content,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.people_outline,
                size: 38,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _userTile(String uid, Map<String, dynamic> data) {
    final name = data['name'] ?? 'Unknown';
    final email = data['email'] ?? 'No email';
    final role = data['role'] ?? 'Unknown';
    final status = (data['status'] ?? 'active').toString();
    final isActive = status.toLowerCase() == 'active';
    final statusColor = isActive ? AppColors.success : AppColors.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppDecor.card(radius: 14),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 10,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onTap: () => showUserDetails(context, data, uid),
          leading: CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: const Icon(Icons.person_outline, color: AppColors.primary),
          ),
          title: Text(
            name.toString(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  email.toString(),
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 3),
                Text(
                  'Role: $role',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.toUpperCase(),
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
          trailing: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
            onSelected: (value) => updateStatus(uid, value),
            itemBuilder: (context) => [
              if (status != 'active')
                const PopupMenuItem(
                  value: 'active',
                  child: Text('Activate User'),
                ),
              if (status != 'disabled')
                const PopupMenuItem(
                  value: 'disabled',
                  child: Text('Disable User'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
