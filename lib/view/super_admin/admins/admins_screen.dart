import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';

class AdminsScreen extends StatefulWidget {
  const AdminsScreen({super.key});

  @override
  State<AdminsScreen> createState() => _AdminsScreenState();
}

class _AdminsScreenState extends State<AdminsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();

  String _search = '';
  String _statusFilter = 'all';

  CollectionReference<Map<String, dynamic>> get _admins =>
      _firestore.collection('users');

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus(String uid, String status) async {
    if (uid == FirebaseAuth.instance.currentUser?.uid) {
      _showMessage('You cannot deactivate your own account.');
      return;
    }

    try {
      await _admins.doc(uid).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      _showMessage('Admin status updated successfully.');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to update status: $e');
    }
  }

  Future<void> _confirmStatusChange(String uid, String currentStatus) async {
    final newStatus = currentStatus == 'active' ? 'disabled' : 'active';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          newStatus == 'active' ? 'Activate Admin?' : 'Disable Admin?',
        ),
        content: Text(
          'Are you sure you want to $newStatus this admin account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(newStatus == 'active' ? 'Activate' : 'Disable'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _updateStatus(uid, newStatus);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  InputDecoration _decoration({String? hint, String? label, IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: AppColors.fieldFill,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  void _showDetails(String uid, Map<String, dynamic> data) {
    final name = data['name'] ?? 'Unknown';
    final email = data['email'] ?? 'No email';
    final status = data['status'] ?? 'Not specified';
    final hostelId = data['hostel_id'] ?? 'Not assigned';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Admin Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detail('Name', name.toString()),
              _detail('Email', email.toString()),
              _detail('Role', 'Admin'),
              _detail('Status', status.toString()),
              _detail('Hostel ID', hostelId.toString()),
              _detail('UID', uid),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _detail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, int value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDecor.card(radius: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '$value',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(35),
      decoration: AppDecor.card(radius: 16),
      child: Column(
        children: [
          const Icon(
            Icons.admin_panel_settings_outlined,
            size: 48,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _adminTile(String uid, Map<String, dynamic> data) {
    final name = (data['name'] ?? 'Unknown').toString();
    final email = (data['email'] ?? 'No email').toString();
    final status = (data['status'] ?? 'inactive').toString().toLowerCase();

    final isActive = status == 'active';
    final isCurrentUser = uid == FirebaseAuth.instance.currentUser?.uid;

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
            horizontal: 18,
            vertical: 10,
          ),
          onTap: () => _showDetails(uid, data),
          leading: CircleAvatar(
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: const Icon(
              Icons.admin_panel_settings_outlined,
              color: AppColors.primary,
            ),
          ),
          title: Text(
            name,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  email,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _statusBadge(status, statusColor),
                    if (isCurrentUser) _statusBadge('YOU', AppColors.primary),
                  ],
                ),
              ],
            ),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (_) => _confirmStatusChange(uid, status),
            itemBuilder: (context) => [
              if (!isActive)
                const PopupMenuItem(
                  value: 'active',
                  child: Text('Activate Admin'),
                ),
              if (isActive && !isCurrentUser)
                const PopupMenuItem(
                  value: 'disabled',
                  child: Text('Disable Admin'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 10,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 650;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _admins.where('role', isEqualTo: 'admin').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Failed to load admins: ${snapshot.error}'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final allAdmins = snapshot.data?.docs ?? [];

        final activeCount = allAdmins.where((doc) {
          return (doc.data()['status'] ?? 'inactive')
                  .toString()
                  .toLowerCase() ==
              'active';
        }).length;

        final filteredAdmins = allAdmins.where((doc) {
          final data = doc.data();

          final name = (data['name'] ?? '').toString().toLowerCase();
          final email = (data['email'] ?? '').toString().toLowerCase();
          final status = (data['status'] ?? 'inactive')
              .toString()
              .toLowerCase();

          final matchesSearch =
              name.contains(_search) || email.contains(_search);

          final matchesStatus =
              _statusFilter == 'all' || status == _statusFilter;

          return matchesSearch && matchesStatus;
        }).toList();

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PLATFORM MANAGEMENT',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Platform Admins',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'View and manage platform administrator accounts.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              GridView.count(
                crossAxisCount: isMobile ? 1 : 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: isMobile ? 4.2 : 2.1,
                children: [
                  _statCard(
                    'Total Admins',
                    allAdmins.length,
                    Icons.admin_panel_settings_outlined,
                  ),
                  _statCard(
                    'Active Admins',
                    activeCount,
                    Icons.verified_user_outlined,
                  ),
                  _statCard(
                    'Disabled Admins',
                    allAdmins.length - activeCount,
                    Icons.block_outlined,
                  ),
                ],
              ),

              const SizedBox(height: 22),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: AppDecor.card(radius: 16),
                child: Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    SizedBox(
                      width: isMobile ? double.infinity : 320,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _search = value.trim().toLowerCase();
                          });
                        },
                        decoration: _decoration(
                          hint: 'Search admin by name or email',
                          icon: Icons.search,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: isMobile ? double.infinity : 200,
                      child: DropdownButtonFormField<String>(
                        initialValue: _statusFilter,
                        decoration: _decoration(label: 'Status'),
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
                            _statusFilter = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Administrator Accounts',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${filteredAdmins.length} records',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              if (filteredAdmins.isEmpty)
                _emptyState(
                  allAdmins.isEmpty
                      ? 'No platform admins found.'
                      : 'No admins match your search.',
                )
              else
                ...filteredAdmins.map((doc) => _adminTile(doc.id, doc.data())),
            ],
          ),
        );
      },
    );
  }
}
