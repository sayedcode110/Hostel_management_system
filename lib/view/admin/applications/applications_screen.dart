import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({super.key});

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedStatus = 'All';

  final List<Map<String, String>> applications = [
    {
      'id': 'APP-001',
      'name': 'Ali Ahmed',
      'email': 'ali@gmail.com',
      'room': 'Single Room',
      'date': '20 Nov 2026',
      'status': 'Pending',
    },
    {
      'id': 'APP-002',
      'name': 'Hassan Raza',
      'email': 'hassan@gmail.com',
      'room': 'Double Room',
      'date': '21 Nov 2026',
      'status': 'Approved',
    },
    {
      'id': 'APP-003',
      'name': 'Usman Khan',
      'email': 'usman@gmail.com',
      'room': 'Triple Room',
      'date': '22 Nov 2026',
      'status': 'Rejected',
    },
    {
      'id': 'APP-004',
      'name': 'Ahmed Ali',
      'email': 'ahmed@gmail.com',
      'room': 'Single Room',
      'date': '23 Nov 2026',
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
    final filteredApplications = applications.where((application) {
      final matchesSearch =
          application['name']!.toLowerCase().contains(
            searchQuery.toLowerCase(),
          ) ||
          application['id']!.toLowerCase().contains(searchQuery.toLowerCase());

      final matchesStatus =
          selectedStatus == 'All' || application['status'] == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Applications',
            subtitle: 'Review and manage student applications',
            userName: 'Admin',
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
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
                            applications.length.toString(),
                            Icons.description_outlined,
                            AppColors.primary,
                          ),
                          _summaryCard(
                            'Pending',
                            _countStatus('Pending').toString(),
                            Icons.pending_actions_outlined,
                            AppColors.warning,
                          ),
                          _summaryCard(
                            'Approved',
                            _countStatus('Approved').toString(),
                            Icons.check_circle_outline,
                            AppColors.success,
                          ),
                          _summaryCard(
                            'Rejected',
                            _countStatus('Rejected').toString(),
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
                            hintText:
                                'Search by student name or application ID...',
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
                              _filterChip('Approved'),
                              _filterChip('Rejected'),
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
                    child: filteredApplications.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(35),
                            child: Center(child: Text('No applications found')),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 28,
                              headingRowColor: WidgetStateProperty.all(
                                AppColors.background,
                              ),
                              columns: const [
                                DataColumn(label: Text('Application ID')),
                                DataColumn(label: Text('Student')),
                                DataColumn(label: Text('Room Preference')),
                                DataColumn(label: Text('Date')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Details')),
                              ],
                              rows: filteredApplications.map((application) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(application['id']!)),
                                    DataCell(
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            application['name']!,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          Text(
                                            application['email']!,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    DataCell(Text(application['room']!)),
                                    DataCell(Text(application['date']!)),
                                    DataCell(
                                      _statusBadge(application['status']!),
                                    ),
                                    DataCell(
                                      IconButton(
                                        onPressed: () {
                                          _showApplicationDetails(
                                            context,
                                            application,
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
                    'Showing ${filteredApplications.length} of ${applications.length} applications',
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
    return applications
        .where((application) => application['status'] == status)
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
      'Approved' => AppColors.success,
      'Rejected' => AppColors.error,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showApplicationDetails(
    BuildContext context,
    Map<String, String> application,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Application Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Application ID: ${application['id']}'),
              const SizedBox(height: 10),
              Text('Student: ${application['name']}'),
              const SizedBox(height: 10),
              Text('Email: ${application['email']}'),
              const SizedBox(height: 10),
              Text('Room: ${application['room']}'),
              const SizedBox(height: 10),
              Text('Date: ${application['date']}'),
              const SizedBox(height: 10),
              Text('Status: ${application['status']}'),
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
