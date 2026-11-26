import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';

class OwnersScreen extends StatefulWidget {
  const OwnersScreen({super.key});

  @override
  State<OwnersScreen> createState() => _OwnersScreenState();
}

class _OwnersScreenState extends State<OwnersScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> owners = [
    {
      'name': 'Ahmed Ali',
      'email': 'ahmed@gmail.com',
      'phone': '+92 300 1234567',
      'location': 'Hyderabad',
      'hostels': '2',
      'status': 'Active',
    },
    {
      'name': 'Usman Khan',
      'email': 'usman@gmail.com',
      'phone': '+92 301 7654321',
      'location': 'Karachi',
      'hostels': '1',
      'status': 'Pending',
    },
    {
      'name': 'Sara Ahmed',
      'email': 'sara@gmail.com',
      'phone': '+92 302 4567890',
      'location': 'Sukkur',
      'hostels': '3',
      'status': 'Active',
    },
    {
      'name': 'Bilal Hussain',
      'email': 'bilal@gmail.com',
      'phone': '+92 303 9876543',
      'location': 'Nawabshah',
      'hostels': '1',
      'status': 'Suspended',
    },
  ];

  List<Map<String, dynamic>> get filteredOwners {
    final query = searchController.text.toLowerCase();

    return owners.where((owner) {
      final matchesSearch =
          owner['name'].toString().toLowerCase().contains(query) ||
          owner['email'].toString().toLowerCase().contains(query) ||
          owner['location'].toString().toLowerCase().contains(query);

      final matchesFilter =
          selectedFilter == 'All' || owner['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get activeCount => owners.where((o) => o['status'] == 'Active').length;

  int get pendingCount => owners.where((o) => o['status'] == 'Pending').length;

  int get suspendedCount =>
      owners.where((o) => o['status'] == 'Suspended').length;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void updateStatus(int index, String status) {
    setState(() {
      owners[index]['status'] = status;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Owner status changed to $status')));
  }

  void showOwnerDialog({Map<String, dynamic>? owner, int? index}) {
    final nameController = TextEditingController(text: owner?['name'] ?? '');
    final emailController = TextEditingController(text: owner?['email'] ?? '');
    final phoneController = TextEditingController(text: owner?['phone'] ?? '');
    final locationController = TextEditingController(
      text: owner?['location'] ?? '',
    );
    final hostelsController = TextEditingController(
      text: owner?['hostels'] ?? '',
    );

    String status = owner?['status'] ?? 'Pending';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(owner == null ? 'Add New Owner' : 'Edit Owner'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _dialogField('Full Name', nameController),
                      _dialogField(
                        'Email Address',
                        emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      _dialogField(
                        'Phone Number',
                        phoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      _dialogField('Location', locationController),
                      _dialogField(
                        'Number of Hostels',
                        hostelsController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(
                          labelText: 'Owner Status',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Active', 'Pending', 'Suspended'].map((s) {
                          return DropdownMenuItem(value: s, child: Text(s));
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => status = value);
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
                    final values = [
                      nameController.text,
                      emailController.text,
                      phoneController.text,
                      locationController.text,
                      hostelsController.text,
                    ];

                    if (values.any((v) => v.trim().isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill all fields')),
                      );
                      return;
                    }

                    if (!emailController.text.contains('@')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter a valid email address'),
                        ),
                      );
                      return;
                    }

                    final newOwner = {
                      'name': nameController.text.trim(),
                      'email': emailController.text.trim(),
                      'phone': phoneController.text.trim(),
                      'location': locationController.text.trim(),
                      'hostels': hostelsController.text.trim(),
                      'status': status,
                    };

                    setState(() {
                      if (index == null) {
                        owners.add(newOwner);
                      } else {
                        owners[index] = newOwner;
                      }
                    });

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          index == null
                              ? 'Owner added successfully'
                              : 'Owner updated successfully',
                        ),
                      ),
                    );
                  },
                  child: Text(owner == null ? 'Add Owner' : 'Save Changes'),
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
      locationController.dispose();
      hostelsController.dispose();
    });
  }

  Widget _dialogField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: CustomTextField(
        label: label,
        hint: 'Enter $label',
        controller: controller,
        keyboardType: keyboardType,
      ),
    );
  }

  void showOwnerDetails(Map<String, dynamic> owner) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Owner Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Full Name', owner['name']),
              _detailRow('Email', owner['email']),
              _detailRow('Phone', owner['phone']),
              _detailRow('Location', owner['location']),
              _detailRow('Total Hostels', owner['hostels']),
              _detailRow('Status', owner['status']),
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

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void deleteOwner(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Owner?'),
          content: const Text('Are you sure you want to delete this owner?'),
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
                setState(() => owners.removeAt(index));
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Owner deleted')));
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
            title: 'Owners Management',
            subtitle: 'Manage all registered hostel owners',
            userName: 'Super Admin',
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
                  const SizedBox(height: 28),
                  _buildOwnerList(),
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
          title: 'Add New Owner',
          icon: Icons.person_add_alt_1,
          onPressed: () => showOwnerDialog(),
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
                    'All Registered Owners',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'View and manage hostel owner accounts.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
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
        'title': 'Total Owners',
        'value': owners.length.toString(),
        'icon': Icons.people_outline,
        'color': AppColors.primary,
      },
      {
        'title': 'Active Owners',
        'value': activeCount.toString(),
        'icon': Icons.verified_user_outlined,
        'color': AppColors.success,
      },
      {
        'title': 'Pending Owners',
        'value': pendingCount.toString(),
        'icon': Icons.pending_actions_outlined,
        'color': AppColors.warning,
      },
      {
        'title': 'Suspended Owners',
        'value': suspendedCount.toString(),
        'icon': Icons.block_outlined,
        'color': AppColors.error,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 1000
            ? 4
            : constraints.maxWidth > 600
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: stats.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 2.1,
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
                  const SizedBox(width: 14),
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

  Widget _buildOwnerList() {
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
            'Owners Directory',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Search Owners',
            hint: 'Search by name, email or location',
            controller: searchController,
            prefixIcon: Icons.search,
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            children: ['All', 'Active', 'Pending', 'Suspended'].map((filter) {
              return ChoiceChip(
                label: Text(filter),
                selected: selectedFilter == filter,
                onSelected: (_) {
                  setState(() => selectedFilter = filter);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          if (filteredOwners.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(child: Text('No owners found')),
            )
          else
            ...filteredOwners.map((owner) {
              final index = owners.indexOf(owner);
              return _ownerTile(owner, index);
            }),
        ],
      ),
    );
  }

  Widget _ownerTile(Map<String, dynamic> owner, int index) {
    final status = owner['status'] as String;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 650;

          final details = Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      owner['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      owner['email'],
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${owner['location']} • ${owner['hostels']} Hostels',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actions = Wrap(
            spacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _statusBadge(status),
              IconButton(
                tooltip: 'View Details',
                onPressed: () => showOwnerDetails(owner),
                icon: const Icon(Icons.visibility_outlined),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    showOwnerDialog(owner: owner, index: index);
                  } else if (value == 'activate') {
                    updateStatus(index, 'Active');
                  } else if (value == 'suspend') {
                    updateStatus(index, 'Suspended');
                  } else if (value == 'pending') {
                    updateStatus(index, 'Pending');
                  } else if (value == 'delete') {
                    deleteOwner(index);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit Owner')),
                  if (status != 'Active')
                    const PopupMenuItem(
                      value: 'activate',
                      child: Text('Activate Owner'),
                    ),
                  if (status != 'Suspended')
                    const PopupMenuItem(
                      value: 'suspend',
                      child: Text('Suspend Owner'),
                    ),
                  if (status != 'Pending')
                    const PopupMenuItem(
                      value: 'pending',
                      child: Text('Set Pending'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Owner'),
                  ),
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

  Widget _statusBadge(String status) {
    final color = status == 'Active'
        ? AppColors.success
        : status == 'Pending'
        ? AppColors.warning
        : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
