import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../models/student_model.dart';

/// One row in "Recent Activities" (a new student or a payment).
class _Activity {
  final IconData icon;
  final String title;
  final String subtitle;
  final DateTime date;
  final Color color;

  const _Activity({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.color,
  });
}

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final HostelStore store = HostelStore.instance;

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

          if (store.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColors.error,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not load data:\n${store.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: store.start,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final statistics = [
            {
              'title': 'Total Students',
              'value': '${store.students.length}',
              'sub': '${store.occupiedBeds} assigned to rooms',
              'tag': 'Students',
              'icon': Icons.people_outline,
              'color': AppColors.primary,
            },
            {
              'title': 'Total Rooms',
              'value': '${store.rooms.length}',
              'sub': '${store.fullRooms} full rooms',
              'tag': 'Rooms',
              'icon': Icons.meeting_room_outlined,
              'color': AppColors.secondary,
            },
            {
              'title': 'Available Beds',
              'value': '${store.availableBeds}',
              'sub': 'of ${store.totalBeds} total beds',
              'tag': 'Beds',
              'icon': Icons.bed_outlined,
              'color': AppColors.success,
            },
            {
              // Same numbers as the Payments screen
              'title': 'Rent Collected',
              'value': formatRs(store.collectedRevenue),
              'sub': 'of ${formatRs(store.monthlyRevenue)} expected',
              'tag': store.currentMonthLabel,
              'icon': Icons.account_balance_wallet_outlined,
              'color': AppColors.amber,
            },
          ];

          return Column(
            children: [
              AppHeader(
                title: 'Dashboard',
                subtitle: 'Monitor your hostel performance and activities',
                userName: store.ownerName.isNotEmpty
                    ? store.ownerName
                    : 'Loading...',
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeCard(),
                      const SizedBox(height: 32),
                      _sectionTitle('Hostel Overview'),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth > 900
                              ? 4
                              : constraints.maxWidth > 550
                              ? 2
                              : 1;

                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: statistics.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 18,
                                  mainAxisSpacing: 18,
                                  mainAxisExtent: 230, // was 200
                                ),
                            itemBuilder: (context, index) {
                              final item = statistics[index];

                              return _StatCard(
                                title: item['title'] as String,
                                value: item['value'] as String,
                                subtitle: item['sub'] as String,
                                tag: item['tag'] as String,
                                icon: item['icon'] as IconData,
                                color: item['color'] as Color,
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                      _sectionTitle('Room Occupancy'),
                      const SizedBox(height: 16),
                      _buildOccupancyCard(),
                      const SizedBox(height: 32),
                      _sectionTitle('Rent Collection'),
                      const SizedBox(height: 16),
                      _buildCollectionCard(),
                      const SizedBox(height: 32),
                      _sectionTitle('Recent Activities'),
                      const SizedBox(height: 16),
                      ..._buildRecentActivities(),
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

  // ---------- Recent activities (real students + real payments) ----------
  List<Widget> _buildRecentActivities() {
    final activities = <_Activity>[];

    // New students
    for (final s in store.students) {
      final room = store.roomById(s.roomId);
      final where = room == null
          ? 'not assigned to a room yet'
          : 'assigned to Room ${room.number}';
      activities.add(
        _Activity(
          icon: Icons.person_add_alt_1_outlined,
          title: 'New student registered',
          subtitle: '${s.fullName} joined the hostel, $where',
          date: s.joinDate,
          color: AppColors.primary,
        ),
      );
    }

    // Payments received
    for (final p in store.payments) {
      Student? student;
      for (final s in store.students) {
        if (s.id == p.studentId) {
          student = s;
          break;
        }
      }
      if (student == null) continue;

      activities.add(
        _Activity(
          icon: Icons.payments_outlined,
          title: 'Payment received',
          subtitle:
              '${student.fullName} paid ${formatRs(p.amount)} via ${p.method.label}',
          date: p.paidAt,
          color: AppColors.success,
        ),
      );
    }

    activities.sort((a, b) => b.date.compareTo(a.date));
    final latest = activities.take(6).toList();

    if (latest.isEmpty) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: AppDecor.card(radius: 14),
          child: const Text(
            'No activity yet. Add students and rooms to see updates here.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ];
    }

    return latest
        .map(
          (a) => _activityItem(
            a.icon,
            a.title,
            a.subtitle,
            _timeAgo(a.date),
            a.color,
          ),
        )
        .toList();
  }

  String _timeAgo(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final days = today.difference(day).inDays;

    if (days <= 0) return 'Today';
    if (days == 1) return 'Yesterday';
    if (days < 7) return '$days days ago';
    return formatDate(date);
  }

  // ---------- WELCOME CARD ----------
  Widget _buildWelcomeCard() {
    return HeroBanner(
      eyebrow: HeroBanner.greeting(),
      title: store.ownerName.isNotEmpty
          ? 'Welcome back, ${store.ownerName}'
          : 'Welcome back!',
      subtitle: store.hostelName.isNotEmpty
          ? '${store.hostelName}  ·  Live snapshot of your hostel'
          : 'Live snapshot of your hostel business',
      trailing: HeroBanner.datePill(),
    );
  }

  Widget _buildOccupancyCard() {
    final percent = (store.occupancyRate * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Bed Occupancy Rate',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percent%',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: store.occupancyRate.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: AppColors.primaryLight,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${store.occupiedBeds} Occupied Beds',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              Text(
                '${store.availableBeds} Available Beds',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Rent collection card (same data as Payments screen) ----------
  Widget _buildCollectionCard() {
    final expected = store.monthlyRevenue;
    final progress = expected == 0
        ? 0.0
        : (store.collectedRevenue / expected).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Rent for ${store.currentMonthLabel}',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '$percent%',
                  style: const TextStyle(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: AppColors.success.withValues(alpha: 0.12),
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            runSpacing: 4,
            children: [
              Text(
                'Collected ${formatRs(store.collectedRevenue)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              Text(
                'Pending ${formatRs(store.pendingRevenue)}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _countChip('${store.fullyPaidCount} Paid', AppColors.success),
              _countChip('${store.partialCount} Partial', Colors.blue),
              _countChip('${store.unpaidCount} Pending', Colors.orange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _countChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _activityItem(
    IconData icon,
    String title,
    String subtitle,
    String time,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: AppDecor.card(radius: 14),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              time,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final String tag;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.tag,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              tag,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
