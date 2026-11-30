import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_colors.dart';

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

  // ADD / EDIT HOSTEL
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
    final ownerController = TextEditingController(
      text: existingData?['ownerName'] ?? '',
    );

    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, dialogSetState) {
            return AlertDialog(
              title: Text(hostelId == null ? 'Add Hostel' : 'Edit Hostel'),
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
                        _formField(
                          controller: ownerController,
                          label: 'Owner Name',
                          icon: Icons.person_outline,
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

                            final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');

                            if (!emailRegex.hasMatch(value.trim())) {
                              return 'Enter a valid email';
                            }

                            return null;
                          },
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
                  onPressed: isSaving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          dialogSetState(() {
                            isSaving = true;
                          });

                          final hostelData = <String, dynamic>{
                            'name': nameController.text.trim(),
                            'address': addressController.text.trim(),
                            'ownerName': ownerController.text.trim(),
                            'phone': phoneController.text.trim(),
                            'email': emailController.text.trim(),
                            'updatedAt': FieldValue.serverTimestamp(),
                          };

                          try {
                            if (hostelId == null) {
                              hostelData['status'] = 'active';
                              hostelData['createdAt'] =
                                  FieldValue.serverTimestamp();

                              await firestore
                                  .collection('hostels')
                                  .add(hostelData);
                            } else {
                              await firestore
                                  .collection('hostels')
                                  .doc(hostelId)
                                  .update(hostelData);
                            }

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            if (!mounted) return;

                            _showMessage(
                              hostelId == null
                                  ? 'Hostel added successfully'
                                  : 'Hostel updated successfully',
                            );
                          } catch (e) {
                            dialogSetState(() {
                              isSaving = false;
                            });

                            if (!dialogContext.mounted) return;

                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Unable to save hostel. Please try again.',
                                ),
                              ),
                            );

                            debugPrint('Hostel save error: $e');
                          }
                        },
                  child: isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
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
    ownerController.dispose();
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
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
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

  // STATUS UPDATE
  Future<void> updateStatus(String hostelId, String status) async {
    try {
      await firestore.collection('hostels').doc(hostelId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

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

  // DELETE
  Future<void> deleteHostel(String hostelId, String hostelName) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Hostel'),
        content: Text(
          'Are you sure you want to delete "$hostelName"? '
          'This action cannot be undone.',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await firestore.collection('hostels').doc(hostelId).delete();

      if (!mounted) return;

      _showMessage('Hostel deleted successfully');
    } catch (e) {
      if (!mounted) return;

      _showMessage('Unable to delete hostel');
      debugPrint('Delete error: $e');
    }
  }

  // DETAILS
  void showHostelDetails(Map<String, dynamic> data, String hostelId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hostel Details'),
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
              fontWeight: FontWeight.w500,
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
        decoration: const InputDecoration(labelText: 'Status'),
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

  // MESSAGE
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // EMPTY STATE
  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.apartment_outlined,
              size: 45,
              color: AppColors.textSecondary,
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

  // HOSTEL CARD
  Widget _buildHostelCard(
    QueryDocumentSnapshot doc,
    Map<String, dynamic> data,
  ) {
    final name = (data['name'] ?? 'Unnamed Hostel').toString();
    final address = (data['address'] ?? 'No address').toString();
    final status = (data['status'] ?? 'active').toString().toLowerCase();
    final isActive = status == 'active';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: AppColors.sidebarSelected,
                    borderRadius: BorderRadius.circular(10),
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
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        address,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Hostel actions',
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
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.success.withValues(alpha: 0.10)
                        : AppColors.error.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isActive ? 'Active' : 'Disabled',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isActive ? AppColors.success : AppColors.error,
                    ),
                  ),
                ),

                const Spacer(),

                TextButton.icon(
                  onPressed: () => showHostelDetails(data, doc.id),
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

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // PAGE HEADER
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'All Hostels',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Manage registered hostels',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => saveHostel(),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(isMobile ? 'Add' : 'Add Hostel'),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // SEARCH + FILTER
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 300,
                  child: TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        search = value.trim().toLowerCase();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Search name or address',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: search.isNotEmpty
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
              ],
            ),

            const SizedBox(height: 20),

            // FIRESTORE DATA
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: firestore.collection('hostels').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return _emptyState(
                      'Unable to load hostels. Please try again.',
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];

                  final filteredDocs = docs.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;

                    final name = (data['name'] ?? '').toString().toLowerCase();

                    final address = (data['address'] ?? '')
                        .toString()
                        .toLowerCase();

                    final status = (data['status'] ?? 'active')
                        .toString()
                        .toLowerCase();

                    final matchesSearch =
                        name.contains(search) || address.contains(search);

                    final matchesStatus =
                        statusFilter == 'all' || status == statusFilter;

                    return matchesSearch && matchesStatus;
                  }).toList();

                  if (filteredDocs.isEmpty) {
                    return _emptyState(
                      search.isNotEmpty || statusFilter != 'all'
                          ? 'No hostels match your search or filter.'
                          : 'No hostels registered yet.',
                    );
                  }

                  return ListView.builder(
                    itemCount: filteredDocs.length,
                    itemBuilder: (context, index) {
                      final doc = filteredDocs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      return _buildHostelCard(doc, data);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
