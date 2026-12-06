import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../layout/admin_layout.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final TextEditingController searchController = TextEditingController();
  final HostelStore store = HostelStore.instance;
  final FirebaseFirestore db = FirebaseFirestore.instance;

  String searchQuery = '';
  String selectedStatus = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'underReview':
        return 'Under Review';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        return 'Pending';
    }
  }

  String _formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    if (value is DateTime) {
      return '${value.day}/${value.month}/${value.year}';
    }

    return 'Not available';
  }

  bool _matchesSearch(Map<String, dynamic> data, String id) {
    final query = searchQuery.toLowerCase().trim();

    if (query.isEmpty) return true;

    final name = (data['applicantName'] ?? '').toString().toLowerCase();
    final email = (data['applicantEmail'] ?? '').toString().toLowerCase();
    final phone = (data['applicantPhone'] ?? '').toString().toLowerCase();

    return name.contains(query) ||
        email.contains(query) ||
        phone.contains(query) ||
        id.toLowerCase().contains(query);
  }

  bool _matchesStatus(Map<String, dynamic> data) {
    if (selectedStatus == 'All') return true;
    return (data['status'] ?? 'pending') == selectedStatus;
  }

  Future<void> _updateStatus({
    required String applicationId,
    required String newStatus,
    String rejectionReason = '',
  }) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final hostelId = store.hostelId;

      if (uid == null || hostelId == null) {
        throw Exception('User or hostel not found');
      }

      final docRef = db.collection('applications').doc(applicationId);
      final applicationDoc = await docRef.get();

      if (!applicationDoc.exists) {
        throw Exception('Application not found');
      }

      final applicationData = applicationDoc.data();

      if (applicationData == null || applicationData['hostelId'] != hostelId) {
        throw Exception('You cannot access this application');
      }

      final userDoc = await db.collection('users').doc(uid).get();
      final userData = userDoc.data() ?? {};

      final reviewerName =
          (userData['full_name'] ??
                  userData['full name'] ??
                  userData['name'] ??
                  store.ownerName)
              .toString();

      final reviewerRole = (userData['role'] ?? store.role).toString();

      await docRef.update({
        'status': newStatus,
        'reviewedBy': uid,
        'reviewedByName': reviewerName,
        'reviewedByRole': reviewerRole,
        'reviewedAt': FieldValue.serverTimestamp(),
        'rejectionReason': newStatus == 'rejected' ? rejectionReason : '',
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Application ${_statusLabel(newStatus)}'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Update failed: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _rejectApplication(String id) async {
    final controller = TextEditingController();

    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reject Application'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Rejection reason',
              hintText: 'Enter reason for rejection',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().length < 5) return;
                Navigator.pop(dialogContext, controller.text.trim());
              },
              child: const Text('Reject'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (reason == null || reason.isEmpty) return;

    await _updateStatus(
      applicationId: id,
      newStatus: 'rejected',
      rejectionReason: reason,
    );
  }

  void _showDetails(String id, Map<String, dynamic> data) {
    final status = (data['status'] ?? 'pending').toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Application Details'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _detail('Application ID', id),
                  _detail('Applicant', data['applicantName']),
                  _detail('Email', data['applicantEmail']),
                  _detail('Phone', data['applicantPhone']),
                  _detail('CNIC', data['applicantCnic']),
                  _detail('Address', data['applicantAddress']),
                  _detail('Hostel', data['hostelName']),
                  _detail('Room Number', data['roomNumber']),
                  _detail('Room Type', data['roomType']),
                  _detail('Persons', data['persons']),
                  _detail('Message', data['message']),
                  _detail('Submitted', _formatDate(data['createdAt'])),
                  _detail('Status', _statusLabel(status)),
                  _detail('Reviewed By', data['reviewedByName']),
                  _detail('Reviewer Role', data['reviewedByRole']),
                  _detail('Reviewed At', _formatDate(data['reviewedAt'])),
                  _detail('Rejection Reason', data['rejectionReason']),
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

  Widget _detail(String label, dynamic value) {
    final text = value == null || value.toString().isEmpty
        ? 'Not available'
        : value.toString();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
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
          const SizedBox(height: 3),
          Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.error;
      case 'underReview':
        return AppColors.primary;
      default:
        return AppColors.warning;
    }
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _statusLabel(status),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _summaryCard(String title, int value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 27),
          Text(
            value.toString(),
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
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = selectedStatus == value;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() => selectedStatus = value);
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildApplications(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final all = docs.map((doc) => doc.data()).toList();

    final filtered = docs.where((doc) {
      final data = doc.data();
      return _matchesSearch(data, doc.id) && _matchesStatus(data);
    }).toList();

    int count(String status) {
      return all.where((data) {
        return (data['status'] ?? 'pending') == status;
      }).length;
    }

    return LayoutBuilder(
      builder: (context, pageConstraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: SizedBox(
            width: pageConstraints.maxWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Application Overview',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 20),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 700
                        ? 4
                        : constraints.maxWidth > 450
                        ? 2
                        : 1;

                    return GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.8,
                      children: [
                        _summaryCard(
                          'Total Applications',
                          all.length,
                          Icons.description_outlined,
                          AppColors.primary,
                        ),
                        _summaryCard(
                          'Pending',
                          count('pending'),
                          Icons.pending_actions_outlined,
                          AppColors.warning,
                        ),
                        _summaryCard(
                          'Approved',
                          count('approved'),
                          Icons.check_circle_outline,
                          AppColors.success,
                        ),
                        _summaryCard(
                          'Rejected',
                          count('rejected'),
                          Icons.cancel_outlined,
                          AppColors.error,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),

                const Text(
                  'All Applications',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() => searchQuery = value);
                        },
                        decoration: InputDecoration(
                          hintText:
                              'Search by name, email or application ID...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 8,
                          children: [
                            _filterChip('All', 'All'),
                            _filterChip('Pending', 'pending'),
                            _filterChip('Under Review', 'underReview'),
                            _filterChip('Approved', 'approved'),
                            _filterChip('Rejected', 'rejected'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: filtered.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(35),
                          child: Center(child: Text('No applications found')),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: constraints.maxWidth,
                                ),
                                child: DataTable(
                                  columnSpacing: 24,
                                  horizontalMargin: 20,
                                  headingRowColor: WidgetStateProperty.all(
                                    AppColors.background,
                                  ),
                                  columns: const [
                                    DataColumn(label: Text('Application ID')),
                                    DataColumn(label: Text('Applicant')),
                                    DataColumn(label: Text('Room')),
                                    DataColumn(label: Text('Date')),
                                    DataColumn(label: Text('Status')),
                                    DataColumn(label: Text('Actions')),
                                  ],
                                  rows: filtered.map((doc) {
                                    final data = doc.data();
                                    final status = (data['status'] ?? 'pending')
                                        .toString();

                                    return DataRow(
                                      cells: [
                                        DataCell(Text(doc.id)),
                                        DataCell(
                                          Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                (data['applicantName'] ??
                                                        'Unknown')
                                                    .toString(),
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                (data['applicantEmail'] ?? '')
                                                    .toString(),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            (data['roomType'] ??
                                                    'Not specified')
                                                .toString(),
                                          ),
                                        ),
                                        DataCell(
                                          Text(_formatDate(data['createdAt'])),
                                        ),
                                        DataCell(_statusBadge(status)),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                tooltip: 'View details',
                                                onPressed: () {
                                                  _showDetails(doc.id, data);
                                                },
                                                icon: const Icon(
                                                  Icons.visibility_outlined,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              if (status != 'approved')
                                                IconButton(
                                                  tooltip: 'Approve',
                                                  onPressed: () {
                                                    _updateStatus(
                                                      applicationId: doc.id,
                                                      newStatus: 'approved',
                                                    );
                                                  },
                                                  icon: const Icon(
                                                    Icons.check_circle_outline,
                                                    color: AppColors.success,
                                                  ),
                                                ),
                                              if (status != 'rejected')
                                                IconButton(
                                                  tooltip: 'Reject',
                                                  onPressed: () {
                                                    _rejectApplication(doc.id);
                                                  },
                                                  icon: const Icon(
                                                    Icons.cancel_outlined,
                                                    color: AppColors.error,
                                                  ),
                                                ),
                                              if (status == 'pending')
                                                IconButton(
                                                  tooltip: 'Under Review',
                                                  onPressed: () {
                                                    _updateStatus(
                                                      applicationId: doc.id,
                                                      newStatus: 'underReview',
                                                    );
                                                  },
                                                  icon: const Icon(
                                                    Icons
                                                        .pending_actions_outlined,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),
                ),

                const SizedBox(height: 15),

                Text(
                  'Showing ${filtered.length} of ${all.length} applications',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hostelId = store.hostelId;

    return AdminLayout(
      selectedIndex: 3,
      title: 'Applications',
      subtitle: 'Review and manage student applications',
      userName: store.ownerName,
      hostelName: store.hostelName,
      child: hostelId == null
          ? const Center(child: Text('No hostel assigned to this account'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: db
                  .collection('applications')
                  .where('hostelId', isEqualTo: hostelId)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Firestore error: ${snapshot.error}'),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                return _buildApplications(snapshot.data?.docs ?? []);
              },
            ),
    );
  }
}
