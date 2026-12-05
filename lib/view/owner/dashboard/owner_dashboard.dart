import 'package:fl_chart/fl_chart.dart';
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

/// One slice of a donut chart.
class _Slice {
  final String label;
  final double value;
  final Color color;

  const _Slice(this.label, this.value, this.color);
}

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({super.key});

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  final HostelStore store = HostelStore.instance;

  /// How many months the rent chart shows (6 or 12).
  int _rentMonths = 6;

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
                                  mainAxisExtent: 230,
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
                      _sectionTitle('Analytics'),
                      const SizedBox(height: 16),
                      _buildRentTrendCard(),
                      const SizedBox(height: 18),
                      _buildDonutRow(),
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

  // ------------------------------------------------------------------
  // Charts
  // ------------------------------------------------------------------

  /// Trading-style chart: rent collected per month (real payments).
  /// Shows the latest month, up/down change vs last month, an
  /// "expected" target line and a hover crosshair with tooltip.
  Widget _buildRentTrendCard() {
    const shortMonths = [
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

    final now = DateTime.now();
    // Safe even if the state field was not initialised (e.g. after hot reload)
    final monthCount = _rentMonths >= 1 ? _rentMonths : 6;
    final months = [
      for (var i = monthCount - 1; i >= 0; i--)
        DateTime(now.year, now.month - i, 1),
    ];
    final keys = months
        .map((d) => '${d.year}-${d.month.toString().padLeft(2, '0')}')
        .toList();
    final labels = months.map((d) => shortMonths[d.month - 1]).toList();

    // Sum real payments per month
    final totals = <String, int>{for (final k in keys) k: 0};
    for (final p in store.payments) {
      if (totals.containsKey(p.month)) {
        totals[p.month] = totals[p.month]! + p.amount;
      }
    }
    final values = keys.map((k) => totals[k]!.toDouble()).toList();
    // Current month uses the same number as the Payments screen
    if (values.isNotEmpty) {
      values[values.length - 1] = store.collectedRevenue.toDouble();
    }

    final n = values.length;
    final last = values.last;
    final prev = n > 1 ? values[n - 2] : last;
    final pct = prev == 0
        ? (last == 0 ? 0.0 : 100.0)
        : (last - prev) / prev * 100;
    final up = last >= prev;
    final trendColor = up ? AppColors.success : Colors.red.shade400;
    final expected = store.monthlyRevenue.toDouble();

    final maxValue = values.fold<double>(0, (m, v) => v > m ? v : m);
    final top = maxValue > expected ? maxValue : expected;
    final maxY = top == 0 ? 1000.0 : top * 1.25;
    final interval = maxY / 4;
    final noData = maxValue == 0;

    String compact(double v) {
      if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
      if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
      return v.toStringAsFixed(0);
    }

    const color = AppColors.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 16, 18),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Rent Collected per Month',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last $monthCount months, from recorded payments',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: AppDecor.card(radius: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final m in const [6, 12])
                      GestureDetector(
                        onTap: () => setState(() => _rentMonths = m),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _rentMonths == m
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${m}M',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _rentMonths == m
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Text(
                formatRs(last.round()),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: trendColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      color: trendColor,
                      size: 20,
                    ),
                    Text(
                      '${pct.abs().toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: trendColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'this month vs last month (${store.currentMonthLabel})',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: Stack(
              children: [
                LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY,
                    minX: 0,
                    maxX: (n - 1).toDouble().clamp(1, 100),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      show: true,
                      horizontalInterval: interval,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: AppColors.border,
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      ),
                      getDrawingVerticalLine: (_) => FlLine(
                        color: AppColors.border.withValues(alpha: 0.5),
                        strokeWidth: 1,
                        dashArray: [4, 4],
                      ),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 46,
                          interval: interval,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              compact(value),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          interval: n > 7 ? 2 : 1,
                          getTitlesWidget: (value, meta) {
                            final i = value.toInt();
                            if (value != i.toDouble() ||
                                i < 0 ||
                                i >= labels.length) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              child: Text(
                                labels[i],
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // Expected monthly rent = the "target" line
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        if (expected > 0)
                          HorizontalLine(
                            y: expected,
                            color: AppColors.amber.withValues(alpha: 0.8),
                            strokeWidth: 1.2,
                            dashArray: [6, 4],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topLeft,
                              padding: const EdgeInsets.only(
                                left: 4,
                                bottom: 2,
                              ),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppColors.amber,
                              ),
                              labelResolver: (_) =>
                                  'Expected ${formatRs(expected.round())}',
                            ),
                          ),
                      ],
                    ),
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      getTouchedSpotIndicator: (barData, indexes) => indexes
                          .map(
                            (_) => TouchedSpotIndicatorData(
                              FlLine(
                                color: AppColors.textSecondary,
                                strokeWidth: 1,
                                dashArray: [4, 4],
                              ),
                              FlDotData(
                                getDotPainter: (s, p, b, i) =>
                                    FlDotCirclePainter(
                                      radius: 5,
                                      color: Colors.white,
                                      strokeWidth: 3,
                                      strokeColor: color,
                                    ),
                              ),
                            ),
                          )
                          .toList(),
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => AppColors.textPrimary,
                        getTooltipItems: (spots) => spots.map((s) {
                          final i = s.x.toInt().clamp(0, labels.length - 1);
                          return LineTooltipItem(
                            '${labels[i]}\n',
                            const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                            children: [
                              TextSpan(
                                text: formatRs(s.y.round()),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: [
                          for (var i = 0; i < n; i++)
                            FlSpot(i.toDouble(), values[i]),
                        ],
                        isCurved: true,
                        curveSmoothness: 0.22,
                        preventCurveOverShooting: true,
                        color: color,
                        barWidth: 2.8,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                            radius: s.x == n - 1 ? 5 : 3.2,
                            color: color,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          ),
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              color.withValues(alpha: 0.30),
                              color.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (noData)
                  const Center(
                    child: Text(
                      'No payments recorded in this period',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Two donut charts: bed occupancy and rent status of students.
  Widget _buildDonutRow() {
    final occupancy = _chartCard(
      title: 'Bed Occupancy',
      subtitle: '${store.occupiedBeds} of ${store.totalBeds} beds in use',
      slices: [
        _Slice('Occupied', store.occupiedBeds.toDouble(), AppColors.primary),
        _Slice('Available', store.availableBeds.toDouble(), AppColors.success),
      ],
      centerTop: '${store.occupiedBeds}',
      centerBottom: 'occupied',
    );

    final rent = _chartCard(
      title: 'Rent Status (${store.currentMonthLabel})',
      subtitle:
          'Collected ${formatRs(store.collectedRevenue)} · Pending ${formatRs(store.pendingRevenue)}',
      slices: [
        _Slice('Paid', store.fullyPaidCount.toDouble(), AppColors.success),
        _Slice('Partial', store.partialCount.toDouble(), Colors.blue),
        _Slice('Pending', store.unpaidCount.toDouble(), Colors.orange),
      ],
      centerTop:
          '${store.fullyPaidCount + store.partialCount + store.unpaidCount}',
      centerBottom: 'students',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: occupancy),
              const SizedBox(width: 18),
              Expanded(child: rent),
            ],
          );
        }
        return Column(children: [occupancy, const SizedBox(height: 18), rent]);
      },
    );
  }

  /// A card with a donut chart on the left and a legend on the right.
  Widget _chartCard({
    required String title,
    required String subtitle,
    required List<_Slice> slices,
    required String centerTop,
    required String centerBottom,
  }) {
    final total = slices.fold<double>(0, (sum, s) => sum + s.value);

    // No data yet: draw a grey ring instead of an empty chart.
    final sections = total == 0
        ? [
            PieChartSectionData(
              value: 1,
              color: AppColors.border,
              title: '',
              radius: 26,
            ),
          ]
        : [
            for (final s in slices)
              if (s.value > 0)
                PieChartSectionData(
                  value: s.value,
                  color: s.color,
                  title: '',
                  radius: 26,
                ),
          ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              SizedBox(
                height: 170,
                width: 170,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sections: sections,
                        centerSpaceRadius: 54,
                        sectionsSpace: total == 0 ? 0 : 3,
                        startDegreeOffset: -90,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          centerTop,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          centerBottom,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final s in slices)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: s.color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                s.label,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            Text(
                              '${s.value.toInt()}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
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
