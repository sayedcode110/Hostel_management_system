import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({super.key});

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> admins = [
    {
      'name': 'Ahmed Ali',
      'email': 'ahmed@gmail.com',
      'phone': '+92 300 1234567',
      'role': 'Hostel Admin',
      'status': 'Active',
    },
    {
      'name': 'Usman Khan',
      'email': 'usman@gmail.com',
      'phone': '+92 301 7654321',
      'role': 'Hostel Admin',
      'status': 'Active',
    },
    {
      'name': 'Bilal Ahmed',
      'email': 'bilal@gmail.com',
      'phone': '+92 302 4567890',
      'role': 'Hostel Admin',
      'status': 'Inactive',
    },
    {
      'name': 'Hassan Raza',
      'email': 'hassan@gmail.com',
      'phone': '+92 303 9876543',
      'role': 'Hostel Admin',
      'status': 'Active',
    },
  ];

  List<Map<String, dynamic>> get filteredAdmins {
    return admins.where((admin) {
      final query = searchController.text.toLowerCase();

      final matchesSearch =
          admin['name'].toString().toLowerCase().contains(query) ||
          admin['email'].toString().toLowerCase().contains(query);

      final matchesFilter =
          selectedFilter == 'All' || admin['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get activeAdmins =>
      admins.where((admin) => admin['status'] == 'Active').length;

  int get inactiveAdmins =>
      admins.where((admin) => admin['status'] == 'Inactive').length;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void showAdminDialog({Map<String, dynamic>? admin, int? index}) {
    final nameController = TextEditingController(text: admin?['name'] ?? '');
    final emailController = TextEditingController(text: admin?['email'] ?? '');
    final phoneController = TextEditingController(text: admin?['phone'] ?? '');

    String status = admin?['status'] ?? 'Active';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(admin == null ? 'Add New Admin' : 'Edit Admin'),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(
                        label: 'Full Name',
                        hint: 'Enter admin name',
                        controller: nameController,
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 15),
                      CustomTextField(
                        label: 'Email Address',
                        hint: 'Enter email',
                        controller: emailController,
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 15),
                      CustomTextField(
                        label: 'Phone Number',
                        hint: 'Enter phone number',
                        controller: phoneController,
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 15),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(
                          labelText: 'Account Status',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Active', 'Inactive'].map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              status = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameController.text.trim().isEmpty ||
                        emailController.text.trim().isEmpty ||
                        phoneController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill all fields')),
                      );
                      return;
                    }

                    final newAdmin = {
                      'name': nameController.text.trim(),
                      'email': emailController.text.trim(),
                      'phone': phoneController.text.trim(),
                      'role': 'Hostel Admin',
                      'status': status,
                    };

                    setState(() {
                      if (index == null) {
                        admins.add(newAdmin);
                      } else {
                        admins[index] = newAdmin;
                      }
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          index == null
                              ? 'Admin added successfully'
                              : 'Admin updated successfully',
                        ),
                      ),
                    );
                  },
                  child: Text(admin == null ? 'Add Admin' : 'Save Changes'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      emailController.dispose();
      phoneController.dispose();
    });
  }

  void deleteAdmin(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Admin?'),
          content: const Text('Are you sure you want to delete this admin?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                setState(() {
                  admins.removeAt(index);
                });

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Admin deleted successfully')),
                );
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Admin Management',
            subtitle: 'Manage your hostel administrators',
            userName: 'Owner',
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopSection(),
                  const SizedBox(height: 25),
                  _buildStatistics(),
                  const SizedBox(height: 30),
                  _buildAdminList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;

        final button = CustomButton(
          title: 'Add New Admin',
          icon: Icons.person_add_alt_1,
          onPressed: () => showAdminDialog(),
          height: 46,
        );

        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: isWide
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Manage Administrators',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Add, update and manage hostel admin accounts.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (!isWide) const SizedBox(height: 15),
            if (isWide)
              SizedBox(width: 180, child: button)
            else
              SizedBox(width: double.infinity, child: button),
          ],
        );
      },
    );
  }

  Widget _buildStatistics() {
    final stats = [
      {
        'title': 'Total Admins',
        'value': admins.length.toString(),
        'icon': Icons.people_outline,
        'color': AppColors.primary,
      },
      {
        'title': 'Active Admins',
        'value': activeAdmins.toString(),
        'icon': Icons.verified_user_outlined,
        'color': AppColors.success,
      },
      {
        'title': 'Inactive Admins',
        'value': inactiveAdmins.toString(),
        'icon': Icons.person_off_outlined,
        'color': AppColors.warning,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 800
            ? 3
            : constraints.maxWidth > 500
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stats.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.5,
          ),
          itemBuilder: (context, index) {
            final item = stats[index];

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    item['icon'] as IconData,
                    color: item['color'] as Color,
                    size: 30,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['value'] as String,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          item['title'] as String,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildAdminList() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'All Administrators',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          CustomTextField(
            label: 'Search Admins',
            hint: 'Search by name or email',
            controller: searchController,
            prefixIcon: Icons.search,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            children: ['All', 'Active', 'Inactive'].map((filter) {
              return ChoiceChip(
                label: Text(filter),
                selected: selectedFilter == filter,
                onSelected: (_) {
                  setState(() {
                    selectedFilter = filter;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          if (filteredAdmins.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Text(
                  'No administrators found',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...filteredAdmins.map((admin) {
              final index = admins.indexOf(admin);

              return _adminTile(admin, index);
            }),
        ],
      ),
    );
  }

  Widget _adminTile(Map<String, dynamic> admin, int index) {
    final isActive = admin['status'] == 'Active';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 550;

          final details = Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: AppColors.primary.withValues(alpha: 0.10),
                child: Text(
                  admin['name'].toString()[0].toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      admin['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      admin['email'],
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      admin['phone'],
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _statusBadge(isActive),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    showAdminDialog(admin: admin, index: index);
                  } else if (value == 'delete') {
                    deleteAdmin(index);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit Admin')),
                  PopupMenuItem(value: 'delete', child: Text('Delete Admin')),
                ],
              ),
            ],
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: details),
                actions,
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              details,
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerRight, child: actions),
            ],
          );
        },
      ),
    );
  }

  Widget _statusBadge(bool isActive) {
    final color = isActive ? AppColors.success : AppColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
