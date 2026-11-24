import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  final List<Map<String, String>> students = [
    {
      'name': 'Ali Ahmed',
      'email': 'ali@gmail.com',
      'room': 'A-101',
      'phone': '03001234567',
      'status': 'Active',
    },
    {
      'name': 'Hassan Raza',
      'email': 'hassan@gmail.com',
      'room': 'B-205',
      'phone': '03012345678',
      'status': 'Active',
    },
    {
      'name': 'Usman Khan',
      'email': 'usman@gmail.com',
      'room': 'C-103',
      'phone': '03123456789',
      'status': 'Inactive',
    },
    {
      'name': 'Ahmed Ali',
      'email': 'ahmed@gmail.com',
      'room': 'A-204',
      'phone': '03211234567',
      'status': 'Active',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredStudents = students.where((student) {
      final name = student['name']!.toLowerCase();
      final email = student['email']!.toLowerCase();

      return name.contains(searchQuery.toLowerCase()) ||
          email.contains(searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Students',
            subtitle: 'Manage all registered hostel students',
            userName: 'Admin',
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'All Students',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () {
                          _showAddStudentDialog(context);
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Student'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search students by name or email...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: filteredStudents.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(35),
                            child: Center(child: Text('No students found')),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 35,
                              headingRowColor: WidgetStateProperty.all(
                                AppColors.background,
                              ),
                              columns: const [
                                DataColumn(label: Text('Student')),
                                DataColumn(label: Text('Email')),
                                DataColumn(label: Text('Room')),
                                DataColumn(label: Text('Phone')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Action')),
                              ],
                              rows: filteredStudents.map((student) {
                                final isActive = student['status'] == 'Active';

                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        student['name']!,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(student['email']!)),
                                    DataCell(Text(student['room']!)),
                                    DataCell(Text(student['phone']!)),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isActive
                                              ? AppColors.success.withValues(
                                                  alpha: 0.10,
                                                )
                                              : AppColors.error.withValues(
                                                  alpha: 0.10,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          student['status']!,
                                          style: TextStyle(
                                            color: isActive
                                                ? AppColors.success
                                                : AppColors.error,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      IconButton(
                                        onPressed: () {
                                          _showStudentDetails(context, student);
                                        },
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          color: AppColors.primary,
                                        ),
                                        tooltip: 'View details',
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
                    'Showing ${filteredStudents.length} of ${students.length} students',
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

  void _showStudentDetails(BuildContext context, Map<String, String> student) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Student Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Name: ${student['name']}'),
              const SizedBox(height: 10),
              Text('Email: ${student['email']}'),
              const SizedBox(height: 10),
              Text('Room: ${student['room']}'),
              const SizedBox(height: 10),
              Text('Phone: ${student['phone']}'),
              const SizedBox(height: 10),
              Text('Status: ${student['status']}'),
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

  void _showAddStudentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Student'),
          content: const Text('Student registration form will be added here.'),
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
