import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/hero_banner.dart';

class AllHostelsScreen extends StatefulWidget {
  const AllHostelsScreen({super.key});

  @override
  State<AllHostelsScreen> createState() => _AllHostelsScreenState();
}

class _AllHostelsScreenState extends State<AllHostelsScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final TextEditingController searchController = TextEditingController();

  String search = '';
  String statusFilter = 'all';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // SAVE SUPER ADMIN ACTIVITY
  Future<void> _logActivity({
    required String action,
    required String description,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      await firestore.collection('activity_logs').add({
        'action': action,
        'description': description,
        'performedBy': user?.email ?? user?.uid ?? 'Super Admin',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Activity log error: $e');
    }
  }

  Future<void> saveHostel({
    String? hostelId,
    Map<String, dynamic>? existingData,
  }) async {
    final nameController = TextEditingController(
      text: existingData?['name'] ?? '',
    );
    final addressController = TextEditingController(
      text: existingData?['address'] ?? '',
    );
    final phoneController = TextEditingController(
      text: existingData?['phone'] ?? '',
    );
    final emailController = TextEditingController(
      text: existingData?['email'] ?? '',
    );

    List<QueryDocumentSnapshot<Map<String, dynamic>>> owners = [];

    try {
      final snapshot = await firestore
          .collection('users')
          .where('role', isEqualTo: 'owner')
          .get();

      owners = snapshot.docs.where((doc) {
        final assignedHostel = (doc.data()['hostelId'] ?? '').toString();
        return assignedHostel.isEmpty || assignedHostel == hostelId;
      }).toList();
    } catch (e) {
      if (mounted) {
        _showMessage('Unable to load owners: $e');
      }
      nameController.dispose();
      addressController.dispose();
      phoneController.dispose();
      emailController.dispose();
      return;
    }

    String? selectedOwnerId = existingData?['ownerId']?.toString();
    if (selectedOwnerId != null &&
        !owners.any((owner) => owner.id == selectedOwnerId)) {
      selectedOwnerId = null;
    }

    if (!mounted) {
      nameController.dispose();
      addressController.dispose();
      phoneController.dispose();
      emailController.dispose();
      return;
    }

    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, dialogSetState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                hostelId == null ? 'Add Hostel' : 'Edit Hostel',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _formField(
                          controller: nameController,
                          label: 'Hostel Name',
                          icon: Icons.apartment_outlined,
                        ),
                        const SizedBox(height: 14),
                        _formField(
                          controller: addressController,
                          label: 'Address',
                          icon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 14),

                        // Actual Owner dropdown.
                        DropdownButtonFormField<String>(
                          initialValue: selectedOwnerId,
                          isExpanded: true,
                          decoration: _inputDecoration(
                            label: 'Assign Owner (Optional)',
                            icon: Icons.person_outline,
                          ),
                          hint: const Text('Select an available owner'),
                          items: owners.map((owner) {
                            final data = owner.data();
                            final name =
                                (data['full_name'] ??
                                        data['name'] ??
                                        data['email'] ??
                                        'Unnamed Owner')
                                    .toString();

                            return DropdownMenuItem<String>(
                              value: owner.id,
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: isSaving
                              ? null
                              : (value) {
                                  dialogSetState(() {
                                    selectedOwnerId = value;
                                  });
                                },
                        ),
                        const SizedBox(height: 14),
                        _formField(
                          controller: phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 14),
                        _formField(
                          controller: emailController,
                          label: 'Email',
                          icon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required';
                            }
                            final regex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                            if (!regex.hasMatch(value.trim())) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        if (owners.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              'No unassigned owners available. You can create the hostel first and assign an owner later.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          dialogSetState(() => isSaving = true);

                          try {
                            final hostelsRef = firestore.collection('hostels');
                            final hostelRef = hostelId == null
                                ? hostelsRef.doc()
                                : hostelsRef.doc(hostelId);

                            final oldOwnerId = (existingData?['ownerId'] ?? '')
                                .toString();

                            final newOwnerId = selectedOwnerId ?? '';

                            final oldOwnerRef = oldOwnerId.isNotEmpty
                                ? firestore.collection('users').doc(oldOwnerId)
                                : null;

                            final newOwnerRef = newOwnerId.isNotEmpty
                                ? firestore.collection('users').doc(newOwnerId)
                                : null;

                            await firestore.runTransaction((transaction) async {
                              // Read all required documents before writes.
                              DocumentSnapshot<Map<String, dynamic>>?
                              hostelSnapshot;
                              DocumentSnapshot<Map<String, dynamic>>?
                              newOwnerSnapshot;
                              DocumentSnapshot<Map<String, dynamic>>?
                              oldOwnerSnapshot;

                              if (hostelId != null) {
                                hostelSnapshot = await transaction.get(
                                  hostelRef,
                                );
                                if (!hostelSnapshot.exists) {
                                  throw Exception('Hostel no longer exists');
                                }
                              }

                              if (newOwnerRef != null) {
                                newOwnerSnapshot = await transaction.get(
                                  newOwnerRef,
                                );

                                if (!newOwnerSnapshot.exists) {
                                  throw Exception(
                                    'Selected owner no longer exists',
                                  );
                                }

                                final ownerData = newOwnerSnapshot.data()!;
                                if (ownerData['role'] != 'owner') {
                                  throw Exception(
                                    'Selected account is not an owner',
                                  );
                                }

                                final assignedHostel =
                                    (ownerData['hostelId'] ?? '').toString();

                                if (assignedHostel.isNotEmpty &&
                                    assignedHostel != hostelId) {
                                  throw Exception(
                                    'This owner is already assigned to another hostel',
                                  );
                                }
                              }

                              if (oldOwnerRef != null &&
                                  oldOwnerId != newOwnerId) {
                                oldOwnerSnapshot = await transaction.get(
                                  oldOwnerRef,
                                );
                              }

                              // Unlink previous owner when assignment changes.
                              if (oldOwnerSnapshot != null &&
                                  oldOwnerSnapshot.exists) {
                                final oldData = oldOwnerSnapshot.data()!;
                                if (oldData['hostelId'] == hostelId) {
                                  transaction.update(oldOwnerRef!, {
                                    'hostelId': FieldValue.delete(),
                                    'hostel_name': FieldValue.delete(),
                                    'updatedAt': FieldValue.serverTimestamp(),
                                  });
                                }
                              }

                              final hostelData = <String, dynamic>{
                                'name': nameController.text.trim(),
                                'address': addressController.text.trim(),
                                'phone': phoneController.text.trim(),
                                'email': emailController.text.trim(),
                                'updatedAt': FieldValue.serverTimestamp(),
                                if (hostelId == null)
                                  'createdAt': FieldValue.serverTimestamp(),
                                if (newOwnerId.isNotEmpty) ...{
                                  'ownerId': newOwnerId,
                                  'ownerName':
                                      (newOwnerSnapshot!.data()!['full_name'] ??
                                              newOwnerSnapshot
                                                  .data()!['name'] ??
                                              '')
                                          .toString(),
                                } else ...{
                                  'ownerId': FieldValue.delete(),
                                  'ownerName': FieldValue.delete(),
                                },
                              };

                              transaction.set(
                                hostelRef,
                                hostelData,
                                SetOptions(merge: true),
                              );

                              // Link the selected owner to this hostel.
                              if (newOwnerRef != null) {
                                transaction.update(newOwnerRef, {
                                  'hostelId': hostelRef.id,
                                  'hostel_name': nameController.text.trim(),
                                  'updatedAt': FieldValue.serverTimestamp(),
                                });
                              }
                            });

                            if (!dialogContext.mounted) return;
                            Navigator.pop(dialogContext);

                            if (!mounted) return;

                            await _logActivity(
                              action: hostelId == null
                                  ? 'Hostel Created'
                                  : 'Hostel Updated',
                              description: hostelId == null
                                  ? 'Hostel "${nameController.text.trim()}" was created.'
                                  : 'Hostel "${nameController.text.trim()}" was updated.',
                            );

                            if (!mounted) return;
                            _showMessage(
                              hostelId == null
                                  ? 'Hostel added successfully'
                                  : 'Hostel and owner connection updated',
                            );
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            dialogSetState(() => isSaving = false);
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Unable to save hostel: $e'),
                              ),
                            );
                            debugPrint('Hostel save error: $e');
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(hostelId == null ? 'Add Hostel' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    emailController.dispose();
  }

  // FORM FIELD
  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: _inputDecoration(label: label, icon: icon),
      validator:
          validator ??
          (value) {
            if (value == null || value.trim().isEmpty) {
              return '$label is required';
            }
            return null;
          },
    );
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration({
    String? label,
    String? hint,
    IconData? icon,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: w),
      );
    }

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.fieldFill,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.5),
    );
  }

  // STATUS UPDATE
  Future<void> updateStatus(String hostelId, String status) async {
    try {
      await firestore.collection('hostels').doc(hostelId).update({
        'status': status,
        'archived': status != 'active',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await _logActivity(
        action: status == 'active' ? 'Hostel Activated' : 'Hostel Disabled',
        description: 'Hostel ID: $hostelId status changed to $status.',
      );

      if (!mounted) return;

      _showMessage(
        status == 'active'
            ? 'Hostel activated successfully'
            : 'Hostel disabled successfully',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to update hostel status');
      debugPrint('Status error: $e');
    }
  }

  // DELETE HOSTEL
  Future<void> deleteHostel(String hostelId, String hostelName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Disable Hostel?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to disable "$hostelName"? '
          'The hostel and its owner connection will remain saved.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Disable'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await firestore.collection('hostels').doc(hostelId).update({
        'status': 'disabled',
        'archived': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await _logActivity(
        action: 'Hostel Archived',
        description: 'Hostel "$hostelName" was disabled. ID: $hostelId',
      );

      if (!mounted) return;
      _showMessage('Hostel disabled successfully');
    } catch (e) {
      if (!mounted) return;
      _showMessage('Unable to disable hostel');
      debugPrint('Archive error: $e');
    }
  }

  // HOSTEL DETAILS
  void showHostelDetails(Map<String, dynamic> data, String hostelId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hostel Details',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _detailRow('Hostel Name', data['name']),
                  _detailRow('Address', data['address']),
                  _detailRow('Owner Name', data['ownerName']),
                  _detailRow('Phone', data['phone']),
                  _detailRow('Email', data['email']),
                  _detailRow('Status', data['status']),
                  _detailRow('Hostel ID', hostelId),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // DETAIL ROW
  Widget _detailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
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

  // STATUS FILTER
  Widget _buildStatusFilter() {
    return SizedBox(
      width: 180,
      child: DropdownButtonFormField<String>(
        initialValue: statusFilter,
        decoration: _inputDecoration(label: 'Status'),
        items: const [
          DropdownMenuItem(value: 'all', child: Text('All Status')),
          DropdownMenuItem(value: 'active', child: Text('Active')),
          DropdownMenuItem(value: 'disabled', child: Text('Disabled')),
        ],
        onChanged: (value) {
          if (value == null) return;

          setState(() {
            statusFilter = value;
          });
        },
      ),
    );
  }

  // SHOW MESSAGE
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // EMPTY STATE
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
                Icons.apartment_outlined,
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

  // HOSTEL INFO LINE
  Widget _infoLine(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 15, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // HOSTEL CARD
  Widget _buildHostelCard(
    QueryDocumentSnapshot doc,
    Map<String, dynamic> data,
    double width,
  ) {
    final name = (data['name'] ?? 'Unnamed Hostel').toString();
    final address = (data['address'] ?? 'No address').toString();
    final owner = (data['ownerName'] ?? '').toString();
    final phone = (data['phone'] ?? '').toString();
    final status = (data['status'] ?? 'active').toString().toLowerCase();

    final isActive = status == 'active';
    final statusColor = isActive ? AppColors.success : AppColors.error;

    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppDecor.card(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.apartment_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Hostel actions',
                  icon: const Icon(
                    Icons.more_vert,
                    color: AppColors.textSecondary,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      saveHostel(hostelId: doc.id, existingData: data);
                    } else if (value == 'active' || value == 'disabled') {
                      updateStatus(doc.id, value);
                    } else if (value == 'delete') {
                      deleteHostel(doc.id, name);
                    } else if (value == 'details') {
                      showHostelDetails(data, doc.id);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'details',
                      child: Text('View Details'),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit Hostel'),
                    ),
                    if (isActive)
                      const PopupMenuItem(
                        value: 'disabled',
                        child: Text('Disable'),
                      )
                    else
                      const PopupMenuItem(
                        value: 'active',
                        child: Text('Activate'),
                      ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Disable / Archive'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (owner.isNotEmpty) _infoLine(Icons.person_outline, owner),
            if (phone.isNotEmpty) _infoLine(Icons.phone_outlined, phone),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isActive ? 'ACTIVE' : 'DISABLED',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: statusColor,
                    ),
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    showHostelDetails(data, doc.id);
                  },
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // MAIN UI
  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore.collection('hostels').snapshots(),
        builder: (context, snapshot) {
          final docs = snapshot.data?.docs ?? [];

          int active = 0;

          for (final d in docs) {
            final data = d.data() as Map<String, dynamic>;
            final status = (data['status'] ?? 'active')
                .toString()
                .toLowerCase();

            if (status == 'active') {
              active++;
            }
          }

          final filteredDocs = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            final name = (data['name'] ?? '').toString().toLowerCase();
            final address = (data['address'] ?? '').toString().toLowerCase();

            final status = (data['status'] ?? 'active')
                .toString()
                .toLowerCase();

            final matchesSearch =
                name.contains(search) || address.contains(search);

            final matchesStatus =
                statusFilter == 'all' || status == statusFilter;

            return matchesSearch && matchesStatus;
          }).toList();

          Widget content;

          if (snapshot.hasError) {
            content = _emptyState('Unable to load hostels. Please try again.');
          } else if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            content = const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: CircularProgressIndicator()),
            );
          } else if (filteredDocs.isEmpty) {
            content = _emptyState(
              search.isNotEmpty || statusFilter != 'all'
                  ? 'No hostels match your search or filter.'
                  : 'No hostels registered yet.',
            );
          } else {
            content = LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 18.0;

                final columns = constraints.maxWidth > 1100
                    ? 3
                    : constraints.maxWidth > 700
                    ? 2
                    : 1;

                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: filteredDocs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;

                    return _buildHostelCard(doc, data, cardWidth);
                  }).toList(),
                );
              },
            );
          }

          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HeroBanner(
                  eyebrow: 'Hostel management',
                  title: 'All Hostels',
                  subtitle: 'Manage registered hostels',
                  stats: [
                    HeroStat('${docs.length}', 'Total'),
                    HeroStat('$active', 'Active'),
                    HeroStat('${docs.length - active}', 'Disabled'),
                  ],
                ),
                const SizedBox(height: 24),

                // SEARCH + FILTER + ADD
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
                            hint: 'Search name or address',
                            icon: Icons.search,
                            suffix: search.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      searchController.clear();

                                      setState(() {
                                        search = '';
                                      });
                                    },
                                    icon: const Icon(Icons.close),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      _buildStatusFilter(),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => saveHostel(),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(isMobile ? 'Add' : 'Add Hostel'),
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
}
