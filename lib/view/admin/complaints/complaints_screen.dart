import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';

class ComplaintsScreen extends StatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  State<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends State<ComplaintsScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedStatus = 'All';

  final List<Map<String, String>> complaints = [
    {
      'id': 'CMP-001',
      'student': 'Ali Ahmed',
      'category': 'Room Maintenance',
      'description': 'Room AC is not working properly.',
      'date': '20 Nov 2026',
      'priority': 'High',
      'status': 'Pending',
    },
    {
      'id': 'CMP-002',
      'student': 'Hassan Raza',
      'category': 'Water Supply',
      'description': 'Water supply is unavailable.',
      'date': '21 Nov 2026',
      'priority': 'Medium',
      'status': 'In Progress',
    },
    {
      'id': 'CMP-003',
      'student': 'Usman Khan',
      'category': 'Electricity',
      'description': 'Room light needs repair.',
      'date': '22 Nov 2026',
      'priority': 'Low',
      'status': 'Resolved',
    },
    {
      'id': 'CMP-004',
      'student': 'Ahmed Ali',
      'category': 'Cleanliness',
      'description': 'Common area needs cleaning.',
      'date': '23 Nov 2026',
      'priority': 'Medium',
      'status': 'Pending',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredComplaints = complaints.where((complaint) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          complaint['student']!.toLowerCase().contains(query) ||
          complaint['id']!.toLowerCase().contains(query) ||
          complaint['category']!.toLowerCase().contains(query);

      final matchesStatus =
          selectedStatus == 'All' || complaint['status'] == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Complaints Management',
            subtitle: 'Review and manage student complaints',
            userName: 'Admin',
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Complaints Overview',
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
                            'Total Complaints',
                            complaints.length.toString(),
                            Icons.report_problem_outlined,
                            AppColors.primary,
                          ),
                          _summaryCard(
                            'Pending',
                            _countStatus('Pending').toString(),
                            Icons.pending_actions_outlined,
                            AppColors.warning,
                          ),
                          _summaryCard(
                            'In Progress',
                            _countStatus('In Progress').toString(),
                            Icons.sync_outlined,
                            AppColors.secondary,
                          ),
                          _summaryCard(
                            'Resolved',
                            _countStatus('Resolved').toString(),
                            Icons.check_circle_outline,
                            AppColors.success,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'All Complaints',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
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
                            setState(() {
                              searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search by student, ID or category...',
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
                              _filterChip('All'),
                              _filterChip('Pending'),
                              _filterChip('In Progress'),
                              _filterChip('Resolved'),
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
                    child: filteredComplaints.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(35),
                            child: Center(child: Text('No complaints found')),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 25,
                              headingRowColor: WidgetStateProperty.all(
                                AppColors.background,
                              ),
                              columns: const [
                                DataColumn(label: Text('Complaint ID')),
                                DataColumn(label: Text('Student')),
                                DataColumn(label: Text('Category')),
                                DataColumn(label: Text('Date')),
                                DataColumn(label: Text('Priority')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Details')),
                              ],
                              rows: filteredComplaints.map((complaint) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(complaint['id']!)),
                                    DataCell(
                                      Text(
                                        complaint['student']!,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(complaint['category']!)),
                                    DataCell(Text(complaint['date']!)),
                                    DataCell(
                                      _priorityBadge(complaint['priority']!),
                                    ),
                                    DataCell(
                                      _statusBadge(complaint['status']!),
                                    ),
                                    DataCell(
                                      IconButton(
                                        onPressed: () {
                                          _showComplaintDetails(
                                            context,
                                            complaint,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'Showing ${filteredComplaints.length} of ${complaints.length} complaints',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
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

  int _countStatus(String status) {
    return complaints
        .where((complaint) => complaint['status'] == status)
        .length;
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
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
        ],
      ),
    );
  }

  Widget _filterChip(String status) {
    final isSelected = selectedStatus == status;

    return ChoiceChip(
      label: Text(status),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          selectedStatus = status;
        });
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _statusBadge(String status) {
    final color = switch (status) {
      'Resolved' => AppColors.success,
      'In Progress' => AppColors.secondary,
      _ => AppColors.warning,
    };

    return _badge(status, color);
  }

  Widget _priorityBadge(String priority) {
    final color = switch (priority) {
      'High' => AppColors.error,
      'Medium' => AppColors.warning,
      _ => AppColors.success,
    };

    return _badge(priority, color);
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showComplaintDetails(
    BuildContext context,
    Map<String, String> complaint,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Complaint Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Complaint ID: ${complaint['id']}'),
              const SizedBox(height: 10),
              Text('Student: ${complaint['student']}'),
              const SizedBox(height: 10),
              Text('Category: ${complaint['category']}'),
              const SizedBox(height: 10),
              Text('Description: ${complaint['description']}'),
              const SizedBox(height: 10),
              Text('Date: ${complaint['date']}'),
              const SizedBox(height: 10),
              Text('Priority: ${complaint['priority']}'),
              const SizedBox(height: 10),
              Text('Status: ${complaint['status']}'),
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
}
