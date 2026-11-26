import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../controllers/super_admin/hostel_controller.dart';
import '../../../models/hostel_model.dart';

class HostelsScreen extends StatefulWidget {
  const HostelsScreen({super.key});

  @override
  State<HostelsScreen> createState() => _HostelsScreenState();
}

class _HostelsScreenState extends State<HostelsScreen> {
  final TextEditingController searchController = TextEditingController();
  final HostelController hostelController = HostelController();

  String selectedFilter = 'All';

  List<HostelModel> get hostels => hostelController.hostels;

  List<HostelModel> get filteredHostels {
    return hostelController.searchHostels(
      searchController.text,
      selectedFilter,
    );
  }

  int get approvedCount => hostelController.approvedCount;
  int get pendingCount => hostelController.pendingCount;
  int get rejectedCount => hostelController.rejectedCount;

  @override
  void initState() {
    super.initState();
    hostelController.addListener(_refreshUI);
    hostelController.loadHostels();
  }

  void _refreshUI() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    hostelController.removeListener(_refreshUI);
    hostelController.dispose();
    searchController.dispose();
    super.dispose();
  }

  // UPDATE HOSTEL STATUS
  Future<void> updateStatus(int index, String status) async {
    try {
      await hostelController.updateStatus(index, status);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hostel status updated to $status')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // ADD / EDIT HOSTEL
  void showHostelDialog({HostelModel? hostel, int? index}) {
    final nameController = TextEditingController(text: hostel?.name ?? '');
    final ownerController = TextEditingController(text: hostel?.owner ?? '');
    final locationController = TextEditingController(
      text: hostel?.location ?? '',
    );
    final phoneController = TextEditingController(text: hostel?.phone ?? '');
    final roomsController = TextEditingController(text: hostel?.rooms ?? '');
    final studentsController = TextEditingController(
      text: hostel?.students ?? '',
    );

    String status = hostel?.status ?? 'Pending';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(hostel == null ? 'Add New Hostel' : 'Edit Hostel'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _dialogField('Hostel Name', nameController),
                      _dialogField('Owner Name', ownerController),
                      _dialogField('Location', locationController),
                      _dialogField('Phone Number', phoneController),
                      _dialogField(
                        'Total Rooms',
                        roomsController,
                        keyboardType: TextInputType.number,
                      ),
                      _dialogField(
                        'Total Students',
                        studentsController,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: const InputDecoration(
                          labelText: 'Hostel Status',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Pending', 'Approved', 'Rejected']
                            .map(
                              (s) => DropdownMenuItem(value: s, child: Text(s)),
                            )
                            .toList(),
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
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final values = [
                      nameController.text,
                      ownerController.text,
                      locationController.text,
                      phoneController.text,
                      roomsController.text,
                      studentsController.text,
                    ];

                    if (values.any((v) => v.trim().isEmpty)) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(content: Text('Please fill all fields')),
                      );
                      return;
                    }

                    final newHostel = HostelModel(
                      id: hostel?.id ?? '',
                      name: nameController.text.trim(),
                      owner: ownerController.text.trim(),
                      location: locationController.text.trim(),
                      phone: phoneController.text.trim(),
                      rooms: roomsController.text.trim(),
                      students: studentsController.text.trim(),
                      status: status,
                    );

                    try {
                      if (index == null) {
                        await hostelController.addHostel(newHostel);
                      } else {
                        await hostelController.updateHostel(index, newHostel);
                      }

                      if (!mounted || !dialogContext.mounted) return;

                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            index == null
                                ? 'Hostel added successfully'
                                : 'Hostel updated successfully',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!mounted || !dialogContext.mounted) return;

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(content: Text('Firebase Error: $e')),
                      );
                    }
                  },
                  child: Text(hostel == null ? 'Add Hostel' : 'Save Changes'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      ownerController.dispose();
      locationController.dispose();
      phoneController.dispose();
      roomsController.dispose();
      studentsController.dispose();
    });
  }

  // DIALOG TEXT FIELD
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

  // DELETE HOSTEL
  Future<void> deleteHostel(int index) async {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Hostel?'),
          content: const Text('Are you sure you want to delete this hostel?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);

                try {
                  await hostelController.deleteHostel(index);

                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Hostel deleted successfully'),
                    ),
                  );
                } catch (e) {
                  if (!mounted || !dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  messenger.showSnackBar(
                    SnackBar(content: Text('Delete Error: $e')),
                  );
                }
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // HOSTEL DETAILS
  void showHostelDetails(HostelModel hostel) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hostel Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Hostel', hostel.name),
              _detailRow('Owner', hostel.owner),
              _detailRow('Location', hostel.location),
              _detailRow('Phone', hostel.phone),
              _detailRow('Total Rooms', hostel.rooms),
              _detailRow('Total Students', hostel.students),
              _detailRow('Status', hostel.status),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Hostel Management',
            subtitle: 'Manage and review all registered hostels',
            userName: 'Super Admin',
          ),
          Expanded(
            child: hostelController.isLoading
                ? const Center(child: CircularProgressIndicator())
                : hostelController.errorMessage != null
                ? Center(child: Text('Error: ${hostelController.errorMessage}'))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopSection(),
                        const SizedBox(height: 25),
                        _buildStatistics(),
                        const SizedBox(height: 28),
                        _buildHostelList(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // TOP SECTION
  Widget _buildTopSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 600;

        final button = CustomButton(
          title: 'Add New Hostel',
          icon: Icons.add_business_outlined,
          onPressed: () => showHostelDialog(),
          height: 46,
        );

        return Flex(
          direction: isWide ? Axis.horizontal : Axis.vertical,
          crossAxisAlignment: isWide
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: isWide ? null : double.infinity,
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All Registered Hostels',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'Review, approve and manage hostel registrations.',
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

  // STATISTICS
  Widget _buildStatistics() {
    final stats = [
      {
        'title': 'Total Hostels',
        'value': hostels.length.toString(),
        'icon': Icons.apartment_outlined,
        'color': AppColors.primary,
      },
      {
        'title': 'Approved',
        'value': approvedCount.toString(),
        'icon': Icons.verified_outlined,
        'color': AppColors.success,
      },
      {
        'title': 'Pending',
        'value': pendingCount.toString(),
        'icon': Icons.pending_actions_outlined,
        'color': AppColors.warning,
      },
      {
        'title': 'Rejected',
        'value': rejectedCount.toString(),
        'icon': Icons.cancel_outlined,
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

  // HOSTEL LIST
  Widget _buildHostelList() {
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
            'Hostel Directory',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Search Hostels',
            hint: 'Search by hostel, owner or location',
            controller: searchController,
            prefixIcon: Icons.search,
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            children: ['All', 'Approved', 'Pending', 'Rejected'].map((filter) {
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
          const SizedBox(height: 18),
          if (filteredHostels.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(child: Text('No hostels found')),
            )
          else
            ...filteredHostels.map((hostel) {
              final index = hostels.indexOf(hostel);
              return _hostelTile(hostel, index);
            }),
        ],
      ),
    );
  }

  // HOSTEL TILE
  Widget _hostelTile(HostelModel hostel, int index) {
    final status = hostel.status;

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
                  Icons.apartment_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hostel.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${hostel.owner} • ${hostel.location}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${hostel.rooms} Rooms • ${hostel.students} Students',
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
                onPressed: () => showHostelDetails(hostel),
                icon: const Icon(Icons.visibility_outlined),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    showHostelDialog(hostel: hostel, index: index);
                  } else if (value == 'approve') {
                    updateStatus(index, 'Approved');
                  } else if (value == 'reject') {
                    updateStatus(index, 'Rejected');
                  } else if (value == 'pending') {
                    updateStatus(index, 'Pending');
                  } else if (value == 'delete') {
                    deleteHostel(index);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Hostel'),
                  ),
                  if (status != 'Approved')
                    const PopupMenuItem(
                      value: 'approve',
                      child: Text('Approve'),
                    ),
                  if (status != 'Rejected')
                    const PopupMenuItem(value: 'reject', child: Text('Reject')),
                  if (status != 'Pending')
                    const PopupMenuItem(
                      value: 'pending',
                      child: Text('Set Pending'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Hostel'),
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

  // STATUS BADGE
  Widget _statusBadge(String status) {
    final color = status == 'Approved'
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
