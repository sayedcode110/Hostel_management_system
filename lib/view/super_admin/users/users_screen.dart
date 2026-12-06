import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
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

  Future<void> updateStatus(String uid, String status) async {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == currentUid) {
      _showMessage('You cannot change your own account status.');
      return;
    }

    try {
      await firestore.collection('users').doc(uid).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _showMessage('User status updated to $status');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to update user status: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void showUserDetails(
    BuildContext dialogContext,
    Map<String, dynamic> data,
    String uid,
  ) {
    showDialog<void>(
      context: dialogContext,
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
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _detailRow(
                    'Name',
                    data['full_name'] ?? data['name'] ?? 'Unknown',
                  ),
                  _detailRow('Email', data['email'] ?? 'No email'),
                  _detailRow('Phone', data['phone'] ?? 'Not provided'),
                  _detailRow('Role', data['role'] ?? 'Unknown'),
                  _detailRow('Status', data['status'] ?? 'active'),
                  _detailRow('Hostel', data['hostel_name'] ?? 'Not assigned'),
                  _detailRow('UID', uid),
                ],
              ),
            ),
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

  Widget _detailRow(String label, dynamic value) {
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
            (value ?? 'Not available').toString(),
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
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: _emptyState('Unable to load users. Please try again.'),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allDocs = snapshot.data?.docs ?? [];

          final activeCount = allDocs.where((doc) {
            final status = (doc.data()['status'] ?? 'active')
                .toString()
                .toLowerCase();
            return status == 'active';
          }).length;

          final filteredDocs = allDocs.where((doc) {
            final data = doc.data();

            final name = (data['full_name'] ?? data['name'] ?? '')
                .toString()
                .toLowerCase();
            final email = (data['email'] ?? '').toString().toLowerCase();
            final role = (data['role'] ?? '').toString().toLowerCase();
            final status = (data['status'] ?? 'active')
                .toString()
                .toLowerCase();

            final matchesSearch =
                name.contains(search) || email.contains(search);

            final matchesRole =
                roleFilter == 'all' ||
                role == roleFilter ||
                (roleFilter == 'admin' && role == 'hostel_admin');

            final matchesStatus =
                statusFilter == 'all' || status == statusFilter;

            return matchesSearch && matchesRole && matchesStatus;
          }).toList();

          Widget content;

          if (filteredDocs.isEmpty) {
            content = _emptyState(
              search.isNotEmpty || roleFilter != 'all' || statusFilter != 'all'
                  ? 'No users match your search or filters.'
                  : 'No users found.',
            );
          } else {
            content = Column(
              children: filteredDocs.map((doc) {
                return _userTile(doc.id, doc.data());
              }).toList(),
            );
          }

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
                    HeroStat('${allDocs.length - activeCount}', 'Inactive'),
                  ],
                ),
                const SizedBox(height: 24),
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
                          isExpanded: true,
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
                            DropdownMenuItem(
                              value: 'user',
                              child: Text('User'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => roleFilter = value);
                          },
                        ),
                      ),
                      SizedBox(
                        width: isMobile ? double.infinity : 180,
                        child: DropdownButtonFormField<String>(
                          initialValue: statusFilter,
                          isExpanded: true,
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
                            DropdownMenuItem(
                              value: 'suspended',
                              child: Text('Suspended'),
                            ),
                            DropdownMenuItem(
                              value: 'pending',
                              child: Text('Pending'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => statusFilter = value);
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
    final name = data['full_name'] ?? data['name'] ?? 'Unknown';
    final email = data['email'] ?? 'No email';
    final role = (data['role'] ?? 'Unknown').toString();
    final status = (data['status'] ?? 'active').toString().toLowerCase();

    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final isCurrentUser = uid == currentUid;
    final isActive = status == 'active';

    final statusColor = isActive
        ? AppColors.success
        : status == 'pending'
        ? AppColors.info
        : AppColors.error;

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
            enabled: !isCurrentUser,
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
