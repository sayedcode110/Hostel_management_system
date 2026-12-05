import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../core/widgets/custom_button.dart';

class OwnerReportsScreen extends StatefulWidget {
  const OwnerReportsScreen({super.key});

  @override
  State<OwnerReportsScreen> createState() => _OwnerReportsScreenState();
}

class _OwnerReportsScreenState extends State<OwnerReportsScreen> {
  final HostelStore store = HostelStore.instance;
  String selectedPeriod = 'This Month';

  bool get _isThisMonth => selectedPeriod == 'This Month';

  // ---------- Real payment numbers for the selected period ----------
  String _monthKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  List<PaymentRecord> get _periodPayments {
    final now = DateTime.now();

    switch (selectedPeriod) {
      case 'This Week':
        final today = DateTime(now.year, now.month, now.day);
        final weekStart = today.subtract(Duration(days: now.weekday - 1));
        return store.payments
            .where((p) => !p.paidAt.isBefore(weekStart))
            .toList();
      case 'Last Month':
        final key = _monthKey(DateTime(now.year, now.month - 1));
        return store.payments.where((p) => p.month == key).toList();
      case 'This Year':
        return store.payments
            .where((p) => p.month.startsWith('${now.year}-'))
            .toList();
      case 'This Month':
      default:
        return store.payments
            .where((p) => p.month == store.currentMonthKey)
            .toList();
    }
  }

  /// Money actually received in the selected period.
  int get _collected {
    // Current month: same capped number as Payments screen and dashboard.
    if (_isThisMonth) return store.collectedRevenue;
    return _periodPayments.fold(0, (sum, p) => sum + p.amount);
  }

  // Dynamically generate the reports list based on real data
  List<Map<String, dynamic>> get _reports => [
    {
      'title': 'Revenue Collected',
      'subtitle': 'Rent actually received',
      'icon': Icons.currency_exchange,
      'color': AppColors.success,
      'value': formatRs(_collected),
      'change': _isThisMonth
          ? 'of ${formatRs(store.monthlyRevenue)} expected'
          : selectedPeriod,
    },
    {
      'title': 'Student Admission Report',
      'subtitle': 'Total active students',
      'icon': Icons.people_outline,
      'color': AppColors.primary,
      'value': '${store.students.length} Students',
      'change': '${store.occupiedBeds} assigned to rooms',
    },
    {
      'title': 'Room Occupancy Report',
      'subtitle': 'Monitor room availability',
      'icon': Icons.meeting_room_outlined,
      'color': AppColors.secondary,
      'value': '${(store.occupancyRate * 100).round()}% Occupied',
      'change': '${store.occupiedBeds} / ${store.totalBeds} Beds',
    },
    {
      'title': _isThisMonth ? 'Pending Rent' : 'Payments Received',
      'subtitle': 'View received and pending payments',
      'icon': Icons.payments_outlined,
      'color': AppColors.amber,
      'value': _isThisMonth
          ? formatRs(store.pendingRevenue)
          : '${_periodPayments.length} Payments',
      'change': _isThisMonth
          ? '${store.fullyPaidCount} paid • ${store.partialCount} partial • ${store.unpaidCount} pending'
          : '${formatRs(_collected)} received',
    },
    {
      'title': 'Total Rooms',
      'subtitle': 'Rooms in your hostel',
      'icon': Icons.meeting_room,
      'color': AppColors.accent,
      'value': '${store.rooms.length} Rooms',
      'change': '${store.availableBeds} beds available',
    },
  ];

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

          return Column(
            children: [
              AppHeader(
                title: 'Reports & Analytics',
                subtitle: 'Monitor hostel performance and financial reports',
                userName: store.ownerName,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeCard(),
                      const SizedBox(height: 25),
                      _buildFilterSection(),
                      const SizedBox(height: 28),
                      _sectionTitle('Performance Overview'),
                      const SizedBox(height: 18),
                      _buildReportCards(),
                      const SizedBox(height: 28),
                      _buildRevenueSection(),
                      const SizedBox(height: 25),
                      _buildPaymentSummary(),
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

  Widget _buildWelcomeCard() {
    final name = store.hostelName.isNotEmpty ? store.hostelName : "Hostel";

    return HeroBanner(
      eyebrow: 'Reports & analytics',
      title: '$name Analytics',
      subtitle: 'Analyze revenue, admissions, occupancy and payments.',
      stats: [
        HeroStat('${store.students.length}', 'Students'),
        HeroStat('${(store.occupancyRate * 100).round()}%', 'Occupancy'),
        HeroStat('${store.rooms.length}', 'Rooms'),
      ],
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppDecor.card(radius: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 550;

          final filter = DropdownButtonFormField<String>(
            initialValue: selectedPeriod,
            decoration: InputDecoration(
              labelText: 'Report Period',
              filled: true,
              fillColor: AppColors.fieldFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items: ['This Week', 'This Month', 'Last Month', 'This Year'].map((
              period,
            ) {
              return DropdownMenuItem(value: period, child: Text(period));
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selectedPeriod = value;
                });
              }
            },
          );

          final exportButton = CustomButton(
            title: 'Export Report',
            icon: Icons.download_outlined,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('PDF Export functionality coming soon!'),
                ),
              );
            },
            height: 48,
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: filter),
                const SizedBox(width: 18),
                SizedBox(width: 180, child: exportButton),
              ],
            );
          }

          return Column(
            children: [
              filter,
              const SizedBox(height: 15),
              SizedBox(width: double.infinity, child: exportButton),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReportCards() {
    final reports = _reports;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 1000
            ? 3
            : constraints.maxWidth > 600
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: reports.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: columns == 1 ? 2.3 : 1.65,
          ),
          itemBuilder: (context, index) {
            return _reportCard(reports[index]);
          },
        );
      },
    );
  }

  Widget _reportCard(Map<String, dynamic> report) {
    final color = report['color'] as Color;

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
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(report['icon'] as IconData, color: color, size: 23),
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_outward,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              report['value'],
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            report['title'],
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            report['change'],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Calculates a real 6-month trend based on student join dates
  Widget _buildRevenueSection() {
    final now = DateTime.now();
    final monthsList = <Map<String, dynamic>>[];

    // Loop backwards through the last 6 months
    for (int i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i);

      // Count how many students joined in this specific month
      final count = store.students.where((s) {
        return s.joinDate.year == monthDate.year &&
            s.joinDate.month == monthDate.month;
      }).length;

      monthsList.add({'month': _monthName(monthDate.month), 'count': count});
    }

    // Find the highest count to scale the bars
    final maxCount = monthsList.fold<int>(
      1,
      (max, item) => (item['count'] as int) > max ? item['count'] as int : max,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admissions Overview (Last 6 Months)',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Number of students who joined per month',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: monthsList.map((item) {
                final count = item['count'] as int;
                final heightFactor = count == 0 ? 0.0 : count / maxCount;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: heightFactor == 0
                                  ? 0.05
                                  : heightFactor,
                              widthFactor: 0.65,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: count == 0
                                      ? null
                                      : const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            AppColors.secondary,
                                            AppColors.primary,
                                          ],
                                        ),
                                  color: count == 0 ? AppColors.border : null,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          item['month'] as String,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    final collected = _collected;
    final expected = store.monthlyRevenue;
    final pending = store.pendingRevenue;

    final collectedProgress = _isThisMonth
        ? (expected == 0 ? 0.0 : (collected / expected).clamp(0.0, 1.0))
        : (collected > 0 ? 1.0 : 0.0);
    final pendingProgress = expected == 0
        ? 0.0
        : (pending / expected).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isThisMonth
                ? 'Payment Summary • ${store.currentMonthLabel}'
                : 'Payment Summary • $selectedPeriod',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 22),
          _paymentRow(
            'Rent Collected',
            formatRs(collected),
            AppColors.success,
            collectedProgress,
          ),
          const SizedBox(height: 20),
          if (_isThisMonth)
            _paymentRow(
              'Pending Payments',
              formatRs(pending),
              AppColors.warning,
              pendingProgress,
            )
          else
            const Text(
              'Expected and pending amounts are only shown for the current month.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _paymentRow(
    String title,
    String amount,
    Color color,
    double progress,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              amount,
              style: TextStyle(fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 9,
            backgroundColor: color.withValues(alpha: 0.12),
            color: color,
          ),
        ),
      ],
    );
  }

  String _monthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month - 1];
  }
}
