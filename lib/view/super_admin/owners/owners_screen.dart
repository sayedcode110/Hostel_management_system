import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/hero_banner.dart';

class OwnersScreen extends StatefulWidget {
  const OwnersScreen({super.key});
  @override
  State<OwnersScreen> createState() => _OwnersScreenState();
}

class _OwnersScreenState extends State<OwnersScreen> {
  final searchController = TextEditingController();
  String filter = 'All';
  final List<Map<String, String>> records = [];

  // Unused controllers, but kept as requested
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController hostelsController = TextEditingController();

  List<Map<String, String>> get visible => records.where((item) {
    final q = searchController.text.trim().toLowerCase();
    final found =
        item['name'].toString().toLowerCase().contains(q) ||
        item['email'].toString().toLowerCase().contains(q) ||
        item['phone'].toString().toLowerCase().contains(q) ||
        item['location'].toString().toLowerCase().contains(q) ||
        item['hostels'].toString().toLowerCase().contains(q);
    return found && (filter == 'All' || item['status'] == filter);
  }).toList();

  int count(String status) =>
      records.where((e) => e['status'] == status).length;

  @override
  void dispose() {
    searchController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    locationController.dispose();
    hostelsController.dispose();
    super.dispose();
  }

  // ---------- THEME HELPERS ----------
  InputDecoration _inputDecoration({
    String? label,
    String? hint,
    IconData? icon,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: c, width: w),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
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
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );

  RoundedRectangleBorder get _dialogShape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(20));

  static const TextStyle _dialogTitle = TextStyle(
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
  );

  void openForm([Map<String, String>? item]) {
    final controllers = <String, TextEditingController>{
      'name': TextEditingController(text: item?['name'] ?? ''),
      'email': TextEditingController(text: item?['email'] ?? ''),
      'phone': TextEditingController(text: item?['phone'] ?? ''),
      'location': TextEditingController(text: item?['location'] ?? ''),
      'hostels': TextEditingController(text: item?['hostels'] ?? ''),
    };
    String status = item?['status'] ?? 'Pending';

    showDialog(
      context: context,
      builder: (dc) => StatefulBuilder(
        builder: (dc, setD) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: _dialogShape,
          title: Text(
            item == null ? 'Add Owner' : 'Edit Owner',
            style: _dialogTitle,
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(
                    'Name',
                    controllers['name']!,
                    keyboard: TextInputType.text,
                    icon: Icons.person_outline,
                  ),
                  _field(
                    'Email',
                    controllers['email']!,
                    keyboard: TextInputType.emailAddress,
                    icon: Icons.email_outlined,
                  ),
                  _field(
                    'Phone',
                    controllers['phone']!,
                    keyboard: TextInputType.phone,
                    icon: Icons.phone_outlined,
                  ),
                  _field(
                    'Location',
                    controllers['location']!,
                    keyboard: TextInputType.text,
                    icon: Icons.location_on_outlined,
                  ),
                  _field(
                    'Hostels count',
                    controllers['hostels']!,
                    keyboard: TextInputType.number,
                    icon: Icons.apartment_outlined,
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: _inputDecoration(label: 'Status'),
                    items: ['Active', 'Pending', 'Suspended']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setD(() => status = v ?? status),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dc),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: _primaryButton,
              onPressed: () {
                if (controllers.values.any((c) => c.text.trim().isEmpty)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please complete all fields')),
                  );
                  return;
                }
                final data = <String, String>{
                  'name': controllers['name']!.text.trim(),
                  'email': controllers['email']!.text.trim(),
                  'phone': controllers['phone']!.text.trim(),
                  'location': controllers['location']!.text.trim(),
                  'hostels': controllers['hostels']!.text.trim(),
                  'status': status,
                };
                setState(() {
                  if (item == null) {
                    records.add(data);
                  } else {
                    records[records.indexOf(item)] = data;
                  }
                });
                Navigator.pop(dc);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      item == null ? 'Owner added' : 'Owner updated',
                    ),
                  ),
                );
              },
              child: Text(item == null ? 'Add' : 'Save'),
            ),
          ],
        ),
      ),
    ).then((_) => controllers.values.forEach((c) => c.dispose()));
  }

  void remove(Map<String, String> item) {
    showDialog(
      context: context,
      builder: (dc) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: const Text('Delete record?', style: _dialogTitle),
        content: const Text(
          'This record will be removed from this screen.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dc),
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
              setState(() => records.remove(item));
              Navigator.pop(dc);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void details(Map<String, String> item) {
    showDialog(
      context: context,
      builder: (dc) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: Text(item['name'] ?? 'Owner Details', style: _dialogTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: item.entries
              .map(
                (e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    '${e.key}: ${e.value}',
                    style: const TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dc),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController c, {
    TextInputType keyboard = TextInputType.text,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: keyboard,
        decoration: _inputDecoration(label: label, icon: icon),
      ),
    );
  }

  Color statusColor(String s) => s == 'Active'
      ? AppColors.success
      : s == 'Pending'
      ? AppColors.warning
      : AppColors.error;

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
              eyebrow: 'Owner management',
              title: 'Owner Directory',
              subtitle: 'Manage, review and update owner records',
              stats: [
                HeroStat('${records.length}', 'Total'),
                HeroStat('${count('Active')}', 'Active'),
                HeroStat('${count('Pending')}', 'Pending'),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _sectionTitle('All Owners')),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => openForm(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Owner'),
                  style: _primaryButton.copyWith(
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _stat('Total', records.length, Icons.groups, AppColors.primary),
                _stat(
                  'Active',
                  count('Active'),
                  Icons.check_circle,
                  AppColors.success,
                ),
                _stat(
                  'Pending',
                  count('Pending'),
                  Icons.schedule,
                  AppColors.warning,
                ),
                _stat(
                  'Suspended',
                  count('Suspended'),
                  Icons.block,
                  AppColors.error,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: AppDecor.card(),
              child: Column(
                children: [
                  TextField(
                    controller: searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: _inputDecoration(
                      hint: 'Search records...',
                      icon: Icons.search,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      children: ['All', 'Active', 'Pending', 'Suspended']
                          .map(
                            (s) => ChoiceChip(
                              label: Text(s),
                              selected: filter == s,
                              onSelected: (_) => setState(() => filter = s),
                              selectedColor: AppColors.primaryLight,
                              labelStyle: TextStyle(
                                color: filter == s
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                              side: const BorderSide(color: AppColors.border),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (visible.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 44),
                      decoration: BoxDecoration(
                        color: AppColors.zebra,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: const BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              records.isEmpty
                                  ? Icons.person_add_alt_1
                                  : Icons.search_off,
                              size: 36,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            records.isEmpty
                                ? 'No owner records yet'
                                : 'No matching records',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            records.isEmpty
                                ? 'Use Add Owner to create your first record.'
                                : 'Try another search or filter.',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ...visible.map((item) => _tile(item)),
                ],
              ),
            ),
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

  Widget _stat(String label, int value, IconData icon, Color color) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(18),
      decoration: AppDecor.card(),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tile(Map<String, String> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppDecor.card(radius: 14),
      child: LayoutBuilder(
        builder: (context, c) => Row(
          children: [
            Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.person, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['name'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.entries
                        .where((e) => e.key != 'status')
                        .map((e) => e.value)
                        .join(' • '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor(item['status']!).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item['status']!.toUpperCase(),
                style: TextStyle(
                  color: statusColor(item['status']!),
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
              onSelected: (v) => v == 'view'
                  ? details(item)
                  : v == 'edit'
                  ? openForm(item)
                  : remove(item),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'view', child: Text('View details')),
                PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
