import 'package:flutter/material.dart';

import '../../controllers/owner/hostel_store.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_header.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/custom_textfield.dart';
import '../../core/widgets/hero_banner.dart';

/// Owner-only page: add, disable/enable hostel admins.
class ManageAdminsPage extends StatefulWidget {
  const ManageAdminsPage({super.key});

  @override
  State<ManageAdminsPage> createState() => _ManageAdminsPageState();
}

class _ManageAdminsPageState extends State<ManageAdminsPage> {
  final HostelStore store = HostelStore.instance;
  final TextEditingController _searchController = TextEditingController();

  String query = '';
  String filter = 'All'; // All, Active, Disabled

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HostelAdmin> get _filtered {
    final q = query.trim().toLowerCase();
    final list = store.admins.where((a) {
      final matchesQuery =
          q.isEmpty ||
          a.fullName.toLowerCase().contains(q) ||
          a.email.toLowerCase().contains(q) ||
          a.phone.contains(q);
      final matchesFilter =
          filter == 'All' ||
          (filter == 'Active' && a.active) ||
          (filter == 'Disabled' && !a.active);
      return matchesQuery && matchesFilter;
    }).toList();

    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  RoundedRectangleBorder get _dialogShape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));

  ButtonStyle get _primaryButton => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );

  Widget _dialogTitle(String text) => Text(
    text,
    style: const TextStyle(
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );

  // ------------------------------------------------------------------
  // Add admin
  // ------------------------------------------------------------------
  void _showAddAdminDialog() {
    final name = TextEditingController();
    final email = TextEditingController();
    final phone = TextEditingController();
    final pass = TextEditingController();
    String? error;
    bool saving = false;
    bool hide = true;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: _dialogShape,
              title: _dialogTitle('Add Hostel Admin'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(
                        label: 'Full Name',
                        hint: 'e.g. Ali Raza',
                        controller: name,
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Email',
                        hint: 'admin@example.com',
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        prefixIcon: Icons.email_outlined,
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Phone (optional)',
                        hint: '03XX-XXXXXXX',
                        controller: phone,
                        keyboardType: TextInputType.phone,
                        prefixIcon: Icons.phone_outlined,
                      ),
                      const SizedBox(height: 14),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Password',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: pass,
                        obscureText: hide,
                        decoration: InputDecoration(
                          hintText: 'At least 6 characters',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              hide ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () => setDialogState(() => hide = !hide),
                          ),
                          filled: true,
                          fillColor: AppColors.fieldFill,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'This admin can manage students, rooms and payments '
                          'of ${store.hostelName} only. Share the email and '
                          'password with them so they can log in.',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            error!,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: _primaryButton,
                  onPressed: saving
                      ? null
                      : () async {
                          setDialogState(() {
                            saving = true;
                            error = null;
                          });

                          final result = await store.createAdmin(
                            fullName: name.text,
                            email: email.text,
                            phone: phone.text,
                            password: pass.text,
                          );

                          if (!dialogCtx.mounted) return;

                          if (result == null) {
                            Navigator.pop(dialogCtx);
                            _snack('Admin added successfully');
                          } else {
                            setDialogState(() {
                              saving = false;
                              error = result;
                            });
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Create Admin'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // View details
  // ------------------------------------------------------------------
  void _showDetailsDialog(HostelAdmin a) {
    Widget row(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '-' : value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: _dialogTitle(a.fullName),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row('Full Name', a.fullName),
              row('Email', a.email),
              row('Phone', a.phone),
              row('Hostel', store.hostelName),
              row('Role', 'Hostel Admin'),
              row('Status', a.active ? 'Active' : 'Disabled'),
              row('Added On', formatDate(a.createdAt)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Enable / disable
  // ------------------------------------------------------------------
  void _toggleActive(HostelAdmin a) {
    if (!a.active) {
      store.setAdminActive(a.uid, true);
      _snack('${a.fullName} enabled');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: _dialogTitle('Disable Admin?'),
        content: Text(
          '${a.fullName} will no longer be able to log in or manage the hostel.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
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
            onPressed: () async {
              try {
                await store.setAdminActive(a.uid, false);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                _snack('${a.fullName} disabled');
              } catch (e) {
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                _snack('Could not disable admin: $e');
              }
            },
            child: const Text('Disable'),
          ),
        ],
      ),
    );
  }

  Future<void> _sendReset(HostelAdmin a) async {
    final r = await store.sendAdminPasswordReset(a.email);
    _snack(r ?? 'Password reset email sent to ${a.email}');
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (store.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!store.canManageAdmins) {
            return const Center(
              child: Text(
                'Only the hostel owner can manage admins.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            );
          }

          final admins = _filtered;
          final active = store.admins.where((a) => a.active).length;
          final disabled = store.admins.length - active;

          return Column(
            children: [
              AppHeader(
                title: 'Hostel Admins',
                subtitle: 'People who can manage your hostel with you',
                userName: store.ownerName,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeroBanner(
                        eyebrow: 'Admin management',
                        title: 'Hostel Admins',
                        subtitle:
                            'Admins manage only ${store.hostelName}. Share their email and password so they can log in.',
                        stats: [
                          HeroStat('${store.admins.length}', 'Total'),
                          HeroStat('$active', 'Active'),
                          HeroStat('$disabled', 'Disabled'),
                        ],
                      ),
                      const SizedBox(height: 24),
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
                              width: 340,
                              child: TextField(
                                controller: _searchController,
                                onChanged: (v) => setState(() => query = v),
                                decoration: InputDecoration(
                                  hintText: 'Search name, email, phone',
                                  prefixIcon: const Icon(Icons.search),
                                  filled: true,
                                  fillColor: AppColors.fieldFill,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            for (final label in const [
                              'All',
                              'Active',
                              'Disabled',
                            ])
                              ChoiceChip(
                                label: Text(label),
                                selected: filter == label,
                                selectedColor: label == 'Disabled'
                                    ? AppColors.error
                                    : AppColors.primary,
                                backgroundColor: AppColors.surface,
                                showCheckmark: false,
                                labelStyle: TextStyle(
                                  color: filter == label
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide(
                                  color: filter == label
                                      ? (label == 'Disabled'
                                            ? AppColors.error
                                            : AppColors.primary)
                                      : AppColors.border,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                onSelected: (_) =>
                                    setState(() => filter = label),
                              ),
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
                              onPressed: _showAddAdminDialog,
                              icon: const Icon(Icons.person_add_alt_1_outlined),
                              label: const Text('Add Admin'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: AppDecor.card(),
                        child: admins.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 50),
                                child: EmptyState(
                                  icon: Icons.admin_panel_settings_outlined,
                                  title: 'No admins found',
                                  message: 'Tap Add Admin to give someone access to your hostel.',
                                ),
                              )
                            : _buildTable(admins),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTable(List<HostelAdmin> admins) {
    const headStyle = TextStyle(
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontSize: 13,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.primaryDark),
              columnSpacing: 28,
              dataRowMinHeight: 60,
              dataRowMaxHeight: 64,
              dividerThickness: 0.6,
              columns: const [
                DataColumn(label: Text('#', style: headStyle)),
                DataColumn(label: Text('Name', style: headStyle)),
                DataColumn(label: Text('Email', style: headStyle)),
                DataColumn(label: Text('Phone', style: headStyle)),
                DataColumn(label: Text('Status', style: headStyle)),
                DataColumn(label: Text('Added', style: headStyle)),
                DataColumn(label: Text('Actions', style: headStyle)),
              ],
              rows: List.generate(admins.length, (index) {
                final a = admins[index];

                return DataRow(
                  color: WidgetStatePropertyAll(
                    index.isOdd ? AppColors.zebra : Colors.white,
                  ),
                  cells: [
                    DataCell(Text('${index + 1}')),
                    DataCell(
                      Text(
                        a.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    DataCell(Text(a.email)),
                    DataCell(Text(a.phone.isEmpty ? '-' : a.phone)),
                    DataCell(
                      StatusBadge(
                        label: a.active ? 'Active' : 'Disabled',
                        color: a.active ? AppColors.primary : AppColors.error,
                      ),
                    ),
                    DataCell(Text(formatDate(a.createdAt))),
                    DataCell(
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.textSecondary,
                        ),
                        onSelected: (value) {
                          if (value == 'details') _showDetailsDialog(a);
                          if (value == 'toggle') _toggleActive(a);
                          if (value == 'reset') _sendReset(a);
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'details',
                            child: Text('View Details'),
                          ),
                          PopupMenuItem(
                            value: 'toggle',
                            child: Text(
                              a.active ? 'Disable Admin' : 'Enable Admin',
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'reset',
                            child: Text('Send Password Reset'),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
