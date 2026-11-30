import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/widgets/hero_banner.dart';

class AdminsScreen extends StatefulWidget {
  const AdminsScreen({super.key});

  @override
  State<AdminsScreen> createState() => _AdminsScreenState();
}

class _AdminsScreenState extends State<AdminsScreen> {
  final TextEditingController searchController = TextEditingController();

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> admins = [
    {
      'name': 'Ali Raza',
      'email': 'ali@gmail.com',
      'phone': '+92 300 1112233',
      'hostel': 'Al Madina Boys Hostel',
      'location': 'Hyderabad',
      'status': 'Active',
    },
    {
      'name': 'Usman Ahmed',
      'email': 'usman@gmail.com',
      'phone': '+92 301 2223344',
      'hostel': 'City Student Hostel',
      'location': 'Karachi',
      'status': 'Pending',
    },
    {
      'name': 'Fatima Noor',
      'email': 'fatima@gmail.com',
      'phone': '+92 302 3334455',
      'hostel': 'Royal Girls Hostel',
      'location': 'Sukkur',
      'status': 'Active',
    },
    {
      'name': 'Bilal Hussain',
      'email': 'bilal@gmail.com',
      'phone': '+92 303 4445566',
      'hostel': 'Student Residence',
      'location': 'Nawabshah',
      'status': 'Suspended',
    },
  ];

  List<Map<String, dynamic>> get filteredAdmins {
    final query = searchController.text.toLowerCase();

    return admins.where((admin) {
      final matchesSearch =
          admin['name'].toString().toLowerCase().contains(query) ||
          admin['email'].toString().toLowerCase().contains(query) ||
          admin['hostel'].toString().toLowerCase().contains(query) ||
          admin['location'].toString().toLowerCase().contains(query);

      final matchesFilter =
          selectedFilter == 'All' || admin['status'] == selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get activeCount => admins.where((a) => a['status'] == 'Active').length;

  int get pendingCount => admins.where((a) => a['status'] == 'Pending').length;

  int get suspendedCount =>
      admins.where((a) => a['status'] == 'Suspended').length;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ---------- THEME HELPERS ----------
  RoundedRectangleBorder get _dialogShape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));

  static const TextStyle _dialogTitle = TextStyle(
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  InputDecoration _inputDecoration({String? label}) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );

    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.fieldFill,
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.5),
    );
  }

  ButtonStyle get _primaryButton => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );

  void updateStatus(int index, String status) {
    setState(() {
      admins[index]['status'] = status;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Admin status changed to $status')));
  }

  void showAdminDialog({Map<String, dynamic>? admin, int? index}) {
    final nameController = TextEditingController(text: admin?['name'] ?? '');
    final emailController = TextEditingController(text: admin?['email'] ?? '');
    final phoneController = TextEditingController(text: admin?['phone'] ?? '');
    final hostelController = TextEditingController(
      text: admin?['hostel'] ?? '',
    );
    final locationController = TextEditingController(
      text: admin?['location'] ?? '',
    );

    String status = admin?['status'] ?? 'Pending';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: _dialogShape,
              title: Text(
                admin == null ? 'Add New Admin' : 'Edit Admin',
                style: _dialogTitle,
              ),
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
                      _dialogField('Hostel Name', hostelController),
                      _dialogField('Location', locationController),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: status,
                        decoration: _inputDecoration(label: 'Admin Status'),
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
                  style: _primaryButton,
                  onPressed: () {
                    final values = [
                      nameController.text,
                      emailController.text,
                      phoneController.text,
                      hostelController.text,
                      locationController.text,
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

                    final newAdmin = {
                      'name': nameController.text.trim(),
                      'email': emailController.text.trim(),
                      'phone': phoneController.text.trim(),
                      'hostel': hostelController.text.trim(),
                      'location': locationController.text.trim(),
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
      hostelController.dispose();
      locationController.dispose();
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

  void showAdminDetails(Map<String, dynamic> admin) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: _dialogShape,
          title: const Text('Admin Details', style: _dialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Full Name', admin['name']),
              _detailRow('Email', admin['email']),
              _detailRow('Phone', admin['phone']),
              _detailRow('Hostel', admin['hostel']),
              _detailRow('Location', admin['location']),
              _detailRow('Status', admin['status']),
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
            width: 90,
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

  void deleteAdmin(int index) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: _dialogShape,
          title: const Text('Delete Admin?', style: _dialogTitle),
          content: const Text(
            'Are you sure you want to delete this admin?',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                setState(() => admins.removeAt(index));
                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Admin deleted')));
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HeroBanner(
              eyebrow: 'Admin management',
              title: 'All Registered Admins',
              subtitle: 'View and manage hostel administrator accounts.',
              stats: [
                HeroStat('${admins.length}', 'Total'),
                HeroStat('$activeCount', 'Active'),
                HeroStat('$pendingCount', 'Pending'),
              ],
            ),
            const SizedBox(height: 24),
            _buildTopSection(),
            const SizedBox(height: 22),
            _buildStatistics(),
            const SizedBox(height: 28),
            _buildAdminList(),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 22,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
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
            Expanded(child: _sectionTitle('Admin Accounts')),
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
        'icon': Icons.admin_panel_settings_outlined,
        'color': AppColors.primary,
      },
      {
        'title': 'Active Admins',
        'value': activeCount.toString(),
        'icon': Icons.verified_user_outlined,
        'color': AppColors.success,
      },
      {
        'title': 'Pending Admins',
        'value': pendingCount.toString(),
        'icon': Icons.pending_actions_outlined,
        'color': AppColors.warning,
      },
      {
        'title': 'Suspended Admins',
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
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 2.1,
          ),
          itemBuilder: (context, index) {
            final item = stats[index];
            final color = item['color'] as Color;

            return Container(
              padding: const EdgeInsets.all(18),
              decoration: AppDecor.card(),
              child: Row(
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(item['icon'] as IconData, color: color),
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
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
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
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admins Directory',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 18),
          CustomTextField(
            label: 'Search Admins',
            hint: 'Search by name, email, hostel or location',
            controller: searchController,
            prefixIcon: Icons.search,
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            children: ['All', 'Active', 'Pending', 'Suspended'].map((filter) {
              final selected = selectedFilter == filter;
              return ChoiceChip(
                label: Text(filter),
                selected: selected,
                selectedColor: AppColors.primaryLight,
                labelStyle: TextStyle(
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                side: const BorderSide(color: AppColors.border),
                onSelected: (_) {
                  setState(() => selectedFilter = filter);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          if (filteredAdmins.isEmpty)
            const Padding(
              padding: EdgeInsets.all(25),
              child: Center(
                child: Text(
                  'No admins found',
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
    final status = admin['status'] as String;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.zebra,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 650;

          final details = Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: AppColors.primary,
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
                    const SizedBox(height: 5),
                    Text(
                      admin['email'],
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${admin['hostel']} • ${admin['location']}',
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
                onPressed: () => showAdminDetails(admin),
                icon: const Icon(
                  Icons.visibility_outlined,
                  color: AppColors.textSecondary,
                ),
              ),
              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    showAdminDialog(admin: admin, index: index);
                  } else if (value == 'activate') {
                    updateStatus(index, 'Active');
                  } else if (value == 'suspend') {
                    updateStatus(index, 'Suspended');
                  } else if (value == 'pending') {
                    updateStatus(index, 'Pending');
                  } else if (value == 'delete') {
                    deleteAdmin(index);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit Admin')),
                  if (status != 'Active')
                    const PopupMenuItem(
                      value: 'activate',
                      child: Text('Activate Admin'),
                    ),
                  if (status != 'Suspended')
                    const PopupMenuItem(
                      value: 'suspend',
                      child: Text('Suspend Admin'),
                    ),
                  if (status != 'Pending')
                    const PopupMenuItem(
                      value: 'pending',
                      child: Text('Set Pending'),
                    ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Admin'),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
