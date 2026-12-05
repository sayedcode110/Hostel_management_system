import 'package:fl_chart/fl_chart.dart';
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
  String _range = '30D'; // chart range: 7D, 30D, 90D, 1Y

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
    if (_isThisMonth) return store.collectedRevenue;
    return _periodPayments.fold(0, (sum, p) => sum + p.amount);
  }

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
                      _buildChartsHeader(),
                      const SizedBox(height: 18),
                      _buildTradingCharts(),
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

  // =====================================================================
  //            LIVE TRADING-STYLE CHARTS (real data, by date)
  // =====================================================================

  static const _ranges = ['7D', '30D', '90D', '1Y'];

  String get _rangeNote => switch (_range) {
    '7D' => 'vs previous 7 days',
    '30D' => 'vs previous 30 days',
    '90D' => 'vs previous 90 days',
    _ => 'vs previous year',
  };

  _Bucket _dayBucket(DateTime d) => _Bucket(
    DateTime(d.year, d.month, d.day),
    DateTime(d.year, d.month, d.day + 1),
    '${d.day} ${_monthName(d.month)}',
  );

  /// Time buckets for the selected range (daily / weekly / monthly).
  List<_Bucket> get _buckets {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (_range) {
      case '7D':
        return [
          for (int i = 6; i >= 0; i--)
            _dayBucket(DateTime(today.year, today.month, today.day - i)),
        ];
      case '90D':
        return [
          for (int i = 12; i >= 0; i--)
            () {
              final start = DateTime(
                today.year,
                today.month,
                today.day + 1 - 7 * (i + 1),
              );
              final end = DateTime(
                today.year,
                today.month,
                today.day + 1 - 7 * i,
              );
              return _Bucket(
                start,
                end,
                '${start.day} ${_monthName(start.month)}',
              );
            }(),
        ];
      case '1Y':
        return [
          for (int i = 11; i >= 0; i--)
            () {
              final m = DateTime(now.year, now.month - i);
              return _Bucket(
                DateTime(m.year, m.month),
                DateTime(m.year, m.month + 1),
                _monthName(m.month),
              );
            }(),
        ];
      case '30D':
      default:
        return [
          for (int i = 29; i >= 0; i--)
            _dayBucket(DateTime(today.year, today.month, today.day - i)),
        ];
    }
  }

  // ---- real data helpers: everything is read from payment / join dates ----
  double _revenueIn(DateTime a, DateTime b) => store.payments
      .where((p) => !p.paidAt.isBefore(a) && p.paidAt.isBefore(b))
      .fold<int>(0, (s, p) => s + p.amount)
      .toDouble();

  double _paymentsIn(DateTime a, DateTime b) => store.payments
      .where((p) => !p.paidAt.isBefore(a) && p.paidAt.isBefore(b))
      .length
      .toDouble();

  double _admissionsIn(DateTime a, DateTime b) => store.students
      .where((s) => !s.joinDate.isBefore(a) && s.joinDate.isBefore(b))
      .length
      .toDouble();

  double _pctChange(double cur, double prev) =>
      prev == 0 ? (cur == 0 ? 0.0 : 100.0) : (cur - prev) / prev * 100;

  String _pctText(double pct) =>
      '${pct >= 0 ? '+' : '-'}${pct.abs().toStringAsFixed(1)}%';

  String _short(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).round()}k';
    return v.round().toString();
  }

  Widget _buildChartsHeader() {
    return Row(
      children: [
        Expanded(child: _sectionTitle('Live Trend Charts')),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: AppDecor.card(radius: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final r in _ranges)
                GestureDetector(
                  onTap: () => setState(() => _range = r),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _range == r
                          ? AppColors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      r,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _range == r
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
    );
  }

  Widget _buildTradingCharts() {
    final buckets = _buckets;
    final labels = buckets.map((b) => b.label).toList();
    final start = buckets.first.start;
    final end = buckets.last.end;
    final prevStart = start.subtract(end.difference(start));

    // Revenue
    final revenue = buckets.map((b) => _revenueIn(b.start, b.end)).toList();
    final revTotal = revenue.fold<double>(0, (a, b) => a + b);
    final revPct = _pctChange(revTotal, _revenueIn(prevStart, start));

    // Payments received
    final pays = buckets.map((b) => _paymentsIn(b.start, b.end)).toList();
    final payTotal = pays.fold<double>(0, (a, b) => a + b);
    final payPct = _pctChange(payTotal, _paymentsIn(prevStart, start));

    // Admissions
    final adms = buckets.map((b) => _admissionsIn(b.start, b.end)).toList();
    final admTotal = adms.fold<double>(0, (a, b) => a + b);
    final admPct = _pctChange(admTotal, _admissionsIn(prevStart, start));

    // Occupancy: built from real join dates, scaled so the latest
    // point equals today's real occupancy.
    final currentOcc = store.occupancyRate * 100;
    final totalStudents = store.students.length;
    final occupancy = buckets.map((b) {
      if (totalStudents == 0) return 0.0;
      final joined = store.students
          .where((s) => s.joinDate.isBefore(b.end))
          .length;
      return currentOcc * joined / totalStudents;
    }).toList();
    final occChange = occupancy.last - occupancy.first;

    final avg = (List<double> v) =>
        v.isEmpty ? 0.0 : v.fold<double>(0, (a, b) => a + b) / v.length;

    final cards = [
      _tradingChart(
        title: 'Revenue',
        subtitle:
            'Rent received per ${_range == '1Y'
                ? 'month'
                : _range == '90D'
                ? 'week'
                : 'day'}',
        values: revenue,
        labels: labels,
        color: AppColors.success,
        format: (v) => formatRs(v.round()),
        headline: formatRs(revTotal.round()),
        badge: _pctText(revPct),
        up: revPct >= 0,
        note: _rangeNote,
        refValue: avg(revenue),
        refLabel: 'Avg',
      ),
      _tradingChart(
        title: 'Bed Occupancy',
        subtitle: 'Occupied beds (%) over time',
        values: occupancy,
        labels: labels,
        color: AppColors.secondary,
        format: (v) => '${v.toStringAsFixed(0)}%',
        headline: '${currentOcc.round()}%',
        badge:
            '${occChange >= 0 ? '+' : '-'}${occChange.abs().toStringAsFixed(1)} pts',
        up: occChange >= 0,
        note: 'since start of range',
        refValue: currentOcc,
        refLabel: 'Now',
        fixedMaxY: 100,
      ),
      _tradingChart(
        title: 'Payments',
        subtitle: 'Payments received',
        values: pays,
        labels: labels,
        color: AppColors.amber,
        format: (v) => '${v.round()}',
        headline: '${payTotal.round()}',
        badge: _pctText(payPct),
        up: payPct >= 0,
        note: _rangeNote,
        refValue: avg(pays),
        refLabel: 'Avg',
      ),
      _tradingChart(
        title: 'Admissions',
        subtitle: 'Students joined',
        values: adms,
        labels: labels,
        color: AppColors.primary,
        format: (v) => '${v.round()}',
        headline: '${admTotal.round()}',
        badge: _pctText(admPct),
        up: admPct >= 0,
        note: _rangeNote,
        refValue: avg(adms),
        refLabel: 'Avg',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 900) {
          return Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 20),
                  Expanded(child: cards[1]),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards[2]),
                  const SizedBox(width: 20),
                  Expanded(child: cards[3]),
                ],
              ),
            ],
          );
        }
        return Column(
          children: [
            for (final c in cards) ...[c, const SizedBox(height: 20)],
          ],
        );
      },
    );
  }

  double _labelInterval(int n) {
    if (n <= 7) return 1;
    if (n <= 14) return 2;
    return 5;
  }

  Widget _tradingChart({
    required String title,
    required String subtitle,
    required List<double> values,
    required List<String> labels,
    required Color color,
    required String Function(double) format,
    required String headline,
    required String badge,
    required bool up,
    required String note,
    required double refValue,
    required String refLabel,
    double? fixedMaxY,
  }) {
    final trendColor = up ? AppColors.success : Colors.red.shade400;
    final n = values.length;
    final maxValue = values.fold<double>(0, (a, b) => b > a ? b : a);
    final maxY = fixedMaxY ?? (maxValue == 0 ? 10.0 : maxValue * 1.25);
    final interval = maxY / 4;
    final noData = maxValue == 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 14, 18),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Text(
                headline,
                style: const TextStyle(
                  fontSize: 26,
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
                      badge,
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
                note,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: Stack(
              children: [
                LineChart(
                  LineChartData(
                    minY: 0,
                    maxY: maxY,
                    minX: 0,
                    maxX: (n - 1).toDouble().clamp(1, 1000),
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
                          reservedSize: 42,
                          interval: interval,
                          getTitlesWidget: (value, meta) => SideTitleWidget(
                            meta: meta,
                            child: Text(
                              fixedMaxY != null
                                  ? '${value.round()}%'
                                  : _short(value),
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          interval: _labelInterval(n),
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
                                  fontSize: 9,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    extraLinesData: ExtraLinesData(
                      horizontalLines: [
                        if (!noData)
                          HorizontalLine(
                            y: refValue,
                            color: color.withValues(alpha: 0.7),
                            strokeWidth: 1,
                            dashArray: [5, 4],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topLeft,
                              padding: const EdgeInsets.only(
                                left: 4,
                                bottom: 2,
                              ),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                              labelResolver: (_) =>
                                  '$refLabel ${format(refValue)}',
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
                                text: format(s.y),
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
                          for (int i = 0; i < n; i++)
                            FlSpot(i.toDouble(), values[i]),
                        ],
                        isCurved: true,
                        curveSmoothness: 0.2,
                        preventCurveOverShooting: true,
                        color: color,
                        barWidth: 2.6,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          checkToShowDot: (spot, _) =>
                              n <= 13 || spot.x == n - 1,
                          getDotPainter: (s, p, b, i) => FlDotCirclePainter(
                            radius: s.x == n - 1 ? 4.5 : 3,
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
                      'No data in this period',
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

class _Bucket {
  final DateTime start;
  final DateTime end;
  final String label;
  const _Bucket(this.start, this.end, this.label);
}
