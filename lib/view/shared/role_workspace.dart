import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/common_widgets.dart';
import '../../controllers/app_controller.dart';
import '../../models/application.dart';
import '../../services/demo_data.dart';

class RoleWorkspace extends StatefulWidget {
  final String role;
  final String title;
  final String subtitle;
  final List<String> menu;
  final int variant;

  const RoleWorkspace({
    super.key,
    required this.role,
    required this.title,
    required this.subtitle,
    required this.menu,
    required this.variant,
  });

  @override
  State<RoleWorkspace> createState() => _RoleWorkspaceState();
}

class _RoleWorkspaceState extends State<RoleWorkspace> {
  int selected = 0;
  final controller = Get.put(AppController());

  IconData iconFor(String s) {
    final t = s.toLowerCase();

    if (t.contains('dashboard')) return Icons.grid_view_rounded;
    if (t.contains('hostel')) return Icons.apartment;
    if (t.contains('owner')) return Icons.business_center;
    if (t.contains('admin') || t.contains('staff')) {
      return Icons.badge_outlined;
    }
    if (t.contains('room') || t.contains('bed')) {
      return Icons.bed_outlined;
    }
    if (t.contains('application') || t.contains('admission')) {
      return Icons.assignment_outlined;
    }
    if (t.contains('student') || t.contains('resident') || t.contains('user')) {
      return Icons.people_alt_outlined;
    }
    if (t.contains('flag') || t.contains('conduct')) {
      return Icons.flag_outlined;
    }
    if (t.contains('payment') || t.contains('fee')) {
      return Icons.payments_outlined;
    }
    if (t.contains('complaint')) return Icons.support_agent;
    if (t.contains('attendance')) return Icons.fact_check_outlined;
    if (t.contains('report')) return Icons.bar_chart;
    if (t.contains('setting')) return Icons.settings_outlined;
    if (t.contains('profile')) return Icons.person_outline;

    return Icons.circle_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 900;

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: wide ? null : Drawer(child: _sidebar()),
      body: Row(
        children: [
          if (wide) SizedBox(width: 250, child: _sidebar()),
          Expanded(
            child: Column(
              children: [
                _topbar(wide),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(wide ? 28 : 17),
                    child: _content(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sidebar() {
    return Container(
      color: AppColors.primaryDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 25, 18, 28),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.apartment, color: Colors.white),
                ),
                const SizedBox(width: 11),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HostelPro',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'MANAGEMENT ERP',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 9,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              widget.role.toUpperCase(),
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: widget.menu.length,
              itemBuilder: (context, i) {
                final active = i == selected;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      setState(() {
                        selected = i;
                      });

                      if (MediaQuery.sizeOf(context).width <= 900) {
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            iconFor(widget.menu[i]),
                            size: 19,
                            color: active ? Colors.white : Colors.white60,
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Text(
                              widget.menu[i],
                              style: TextStyle(
                                color: active ? Colors.white : Colors.white70,
                                fontSize: 13,
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          if (active)
                            const Icon(
                              Icons.chevron_right,
                              color: Colors.white,
                              size: 17,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          ListTile(
            leading: const Icon(Icons.help_outline, color: Colors.white60),
            title: const Text(
              'Help & support',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            onTap: () {
              Get.snackbar('Help & support', 'Support centre preview');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white60),
            title: const Text(
              'Sign out',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            onTap: () {
              Get.offAllNamed('/');
            },
          ),
        ],
      ),
    );
  }

  Widget _topbar(bool wide) {
    return Container(
      height: 72,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          if (!wide)
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                  icon: const Icon(Icons.menu),
                );
              },
            ),
          Expanded(
            child: Text(
              widget.menu[selected],
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          if (wide)
            SizedBox(
              width: 220,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search anything...',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  contentPadding: EdgeInsets.zero,
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 14),
          IconButton(
            onPressed: () {
              Get.snackbar('Notifications', 'You are all caught up.');
            },
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 17,
            backgroundColor: Color(0xFFE9EDFF),
            child: Icon(Icons.person, color: AppColors.primary, size: 19),
          ),
          const SizedBox(width: 9),
          if (wide)
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Demo account',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Management panel',
                  style: TextStyle(fontSize: 10, color: AppColors.muted),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _content() {
    if (selected == 0) return _dashboard();

    final name = widget.menu[selected];
    final lower = name.toLowerCase();

    if (lower.contains('application') || lower.contains('admission')) {
      return _applications(name);
    }

    if (lower.contains('hostel') && widget.variant == 0) {
      return _hostels(name);
    }

    if (lower.contains('room') || lower.contains('bed')) {
      return _rooms(name);
    }

    if (lower.contains('flag') || lower.contains('conduct')) {
      return _flags(name);
    }

    if (lower.contains('explore')) {
      return _explore(name);
    }

    if (lower.contains('apply')) {
      return _apply(name);
    }

    return _generic(name);
  }

  Widget _dashboard() {
    final isGlobal = widget.variant == 0;
    final isUser = widget.variant == 3;

    final stats = isGlobal
        ? [
            ('Total hostels', '24', Icons.apartment, AppColors.primary),
            (
              'Active owners',
              '19',
              Icons.business_center,
              const Color(0xFF18A879),
            ),
            (
              'Total residents',
              '2,840',
              Icons.people_alt,
              const Color(0xFF9B6AE0),
            ),
            (
              'Pending reviews',
              '18',
              Icons.pending_actions,
              const Color(0xFFE5A13A),
            ),
          ]
        : isUser
        ? [
            ('Applications', '2', Icons.assignment, AppColors.primary),
            ('Active stay', '1', Icons.hotel, const Color(0xFF18A879)),
            ('Pending dues', 'Rs 0', Icons.payments, const Color(0xFFE5A13A)),
            (
              'Notifications',
              '3',
              Icons.notifications_none,
              const Color(0xFF9B6AE0),
            ),
          ]
        : [
            ('Total rooms', '42', Icons.meeting_room, AppColors.primary),
            ('Occupied beds', '98', Icons.bed, const Color(0xFF18A879)),
            (
              'Pending applications',
              '12',
              Icons.assignment,
              const Color(0xFFE5A13A),
            ),
            (
              'Monthly collection',
              'Rs 8.4L',
              Icons.payments,
              const Color(0xFF9B6AE0),
            ),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: '${widget.title} 👋',
          subtitle: widget.subtitle,
          trailing: isGlobal
              ? PrimaryButton(
                  label: 'Add new hostel',
                  onPressed: () => _showForm('Add new hostel'),
                  icon: Icons.add_business,
                )
              : null,
        ),
        const SizedBox(height: 22),
        GridView.count(
          crossAxisCount: MediaQuery.sizeOf(context).width > 1100
              ? 4
              : MediaQuery.sizeOf(context).width > 600
              ? 2
              : 1,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: MediaQuery.sizeOf(context).width > 600 ? 1.65 : 2.5,
          children: stats
              .map(
                (s) => StatCard(
                  label: s.$1,
                  value: s.$2,
                  icon: s.$3,
                  color: s.$4,
                  change: '+8.2%',
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 26),
        if (isGlobal)
          _hostelOverview()
        else if (isUser)
          _userSummary()
        else
          _applications('Recent applications'),
      ],
    );
  }

  Widget _hostelOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          title: 'Hostel performance',
          subtitle: 'Overview of registered properties',
        ),
        const SizedBox(height: 12),
        ...DemoData.hostels.map(
          (h) => Card(
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.apartment,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${h.city} • ${h.type}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusPill(h.active ? 'Active' : 'Inactive'),
                      const SizedBox(width: 10),
                      Text(
                        '${(h.occupancy * 100).round()}%',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: h.occupancy,
                      minHeight: 7,
                      backgroundColor: AppColors.background,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${h.occupied} / ${h.beds} beds occupied',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Owner: ${h.owner}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _applications(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: title,
          subtitle: 'Review and manage admission requests',
          trailing: TextButton.icon(
            onPressed: () => _showForm('New application'),
            icon: const Icon(Icons.add),
            label: const Text('New'),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Obx(
            () => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 28,
                headingTextStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.muted,
                  fontSize: 11,
                ),
                columns: const [
                  DataColumn(label: Text('APPLICATION')),
                  DataColumn(label: Text('APPLICANT')),
                  DataColumn(label: Text('HOSTEL')),
                  DataColumn(label: Text('ROOM')),
                  DataColumn(label: Text('DATE')),
                  DataColumn(label: Text('STATUS')),
                  DataColumn(label: Text('ACTION')),
                ],
                rows: controller.applications.map((a) {
                  return DataRow(
                    cells: [
                      DataCell(Text(a.id)),
                      DataCell(Text(a.applicant)),
                      DataCell(Text(a.hostel)),
                      DataCell(Text(a.roomType)),
                      DataCell(Text(a.submitted)),
                      DataCell(StatusPill(_status(a.status))),
                      DataCell(
                        PopupMenuButton<String>(
                          onSelected: (v) {
                            controller.updateApplication(
                              a.id,
                              v == 'Approve'
                                  ? ApplicationStatus.approved
                                  : ApplicationStatus.rejected,
                            );
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(
                              value: 'Approve',
                              child: Text('Approve'),
                            ),
                            PopupMenuItem(
                              value: 'Reject',
                              child: Text('Reject'),
                            ),
                          ],
                          child: const Icon(Icons.more_horiz),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _status(ApplicationStatus s) {
    return switch (s) {
      ApplicationStatus.pending => 'Pending',
      ApplicationStatus.approved => 'Approved',
      ApplicationStatus.rejected => 'Rejected',
      ApplicationStatus.underReview => 'Under review',
    };
  }

  Widget _hostels(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: title,
          subtitle: 'All registered hostel properties',
          trailing: PrimaryButton(
            label: 'Add hostel',
            onPressed: () => _showForm('Add new hostel'),
          ),
        ),
        const SizedBox(height: 16),
        ...DemoData.hostels.map(
          (h) => Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(.1),
                child: const Icon(Icons.apartment, color: AppColors.primary),
              ),
              title: Text(
                h.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text('${h.address}\n${h.owner} • ${h.phone}'),
              isThreeLine: true,
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const StatusPill('Active'),
                  Text(
                    '${h.occupied}/${h.beds} beds',
                    style: const TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ],
              ),
              onTap: () => _showForm('Edit ${h.name}'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rooms(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: title,
          subtitle: 'Room inventory and bed availability',
          trailing: PrimaryButton(
            label: 'Add room',
            onPressed: () => _showForm('Add room'),
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: MediaQuery.sizeOf(context).width > 900
                ? 3
                : MediaQuery.sizeOf(context).width > 600
                ? 2
                : 1,
            childAspectRatio: 2.15,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: DemoData.rooms.length,
          itemBuilder: (context, i) {
            final r = DemoData.rooms[i];

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Room ${r.number}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const Spacer(),
                        StatusPill(r.available ? 'Available' : 'Full'),
                      ],
                    ),
                    Text(
                      '${r.type} • ${r.floor} floor',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          '${r.occupied}/${r.beds} beds occupied',
                          style: const TextStyle(fontSize: 12),
                        ),
                        const Spacer(),
                        Text(
                          'Rs ${r.fee.toStringAsFixed(0)} / mo',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: r.beds > 0 ? r.occupied / r.beds : 0,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _flags(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: title,
          subtitle: 'Review user conduct reports and verification status',
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: Color(0xFFE39A24)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Conduct and flag review',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                const Text(
                  'A flag is a report, not a final finding. Verify evidence, notify the affected user and provide an appeal or dispute process before displaying a confirmed status.',
                  style: TextStyle(
                    color: AppColors.muted,
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                ...[
                  'USR-1082 • Repeated property damage',
                  'USR-1044 • Unpaid hostel dues',
                  'USR-0991 • Disciplinary complaint',
                ].map(
                  (e) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      e,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'Status: awaiting review',
                      style: TextStyle(fontSize: 11),
                    ),
                    trailing: TextButton(
                      onPressed: () => _showForm('Review flag'),
                      child: const Text('Review'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _explore(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: title, subtitle: 'Find a suitable place to stay'),
        const SizedBox(height: 14),
        ...DemoData.hostels.map(
          (h) => Card(
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                children: [
                  Container(
                    width: 65,
                    height: 65,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF0FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.apartment,
                      size: 30,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${h.city} • ${h.type}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${h.rooms} rooms • ${h.beds - h.occupied} beds available',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rs ${h.monthlyFee.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const Text(
                        '/ month',
                        style: TextStyle(fontSize: 10, color: AppColors.muted),
                      ),
                      const SizedBox(height: 7),
                      FilledButton(
                        onPressed: () => _showForm('Apply to ${h.name}'),
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _apply(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: title,
          subtitle: 'Submit your hostel admission request',
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Application details',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                _field('Full name', 'Enter your full name'),
                _field('Phone number', '03XX XXXXXXX'),
                _field(
                  'Select hostel',
                  'Choose from available hostels',
                  dropdown: true,
                ),
                _field(
                  'Preferred room',
                  'Single / 2 Sharing / 3 Sharing',
                  dropdown: true,
                ),
                _field(
                  'Number of persons',
                  '1',
                  keyboard: TextInputType.number,
                ),
                _field(
                  'Additional information',
                  'Any special requirements',
                  lines: 3,
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  label: 'Submit application',
                  onPressed: () {
                    Get.snackbar(
                      'Application submitted',
                      'Demo request submitted successfully.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  icon: Icons.send,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _userSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your current stay',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
            const SizedBox(height: 13),
            const Row(
              children: [
                Icon(Icons.apartment, color: AppColors.primary, size: 30),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Royal Residency',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Room 204 • Bed B',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                StatusPill('Active'),
              ],
            ),
            const Divider(height: 28),
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Next fee due',
                    style: TextStyle(color: AppColors.muted),
                  ),
                ),
                Text(
                  '05 Dec 2026',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _generic(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: title,
          subtitle:
              'Manage ${title.toLowerCase()} and keep your records up to date',
          trailing: PrimaryButton(
            label: 'Add new',
            onPressed: () => _showForm('Add $title'),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 3 : 1,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.1,
          children: [
            StatCard(
              label: 'Total records',
              value: '128',
              icon: Icons.folder_open,
            ),
            StatCard(
              label: 'Active',
              value: '112',
              icon: Icons.check_circle_outline,
              color: const Color(0xFF18A879),
            ),
            StatCard(
              label: 'Needs attention',
              value: '16',
              icon: Icons.pending_actions,
              color: const Color(0xFFE5A13A),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Quick actions',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showForm('Create record'),
                      icon: const Icon(Icons.add),
                      label: const Text('Create record'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Get.snackbar('Export', 'Demo export action');
                      },
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Export report'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Get.snackbar('Filters', 'Filters preview');
                      },
                      icon: const Icon(Icons.filter_list),
                      label: const Text('Filter'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    String hint, {
    bool dropdown = false,
    TextInputType? keyboard,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
          const SizedBox(height: 7),
          if (dropdown)
            DropdownButtonFormField<String>(
              items:
                  (label == 'Select hostel'
                          ? DemoData.hostels.map((h) => h.name).toList()
                          : ['Single', '2 Sharing', '3 Sharing', '4 Sharing'])
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
              onChanged: (_) {},
              decoration: InputDecoration(hintText: hint),
            )
          else
            TextFormField(
              keyboardType: keyboard,
              maxLines: lines,
              decoration: InputDecoration(hintText: hint),
            ),
        ],
      ),
    );
  }

  void _showForm(String title) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: const SizedBox(
          width: 380,
          child: Text(
            'This is a UI preview form. Connect Firebase to save and manage real records.',
            style: TextStyle(height: 1.5),
          ),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Close')),
          FilledButton(
            onPressed: () {
              Get.back();
              Get.snackbar('Saved', 'Demo action completed.');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
