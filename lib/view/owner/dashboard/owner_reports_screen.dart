import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/custom_button.dart';

class OwnerReportsScreen extends StatefulWidget {
  const OwnerReportsScreen({super.key});

  @override
  State<OwnerReportsScreen> createState() => _OwnerReportsScreenState();
}

class _OwnerReportsScreenState extends State<OwnerReportsScreen> {
  String selectedPeriod = 'This Month';

  final List<Map<String, dynamic>> reports = [
    {
      'title': 'Monthly Revenue Report',
      'subtitle': 'View monthly hostel income',
      'icon': Icons.currency_exchange,
      'color': Color(0xFF16A34A),
      'value': 'Rs. 8,50,000',
      'change': '+12.5%',
    },
    {
      'title': 'Student Admission Report',
      'subtitle': 'Track student admissions',
      'icon': Icons.people_outline,
      'color': Color(0xFF2563EB),
      'value': '48 Students',
      'change': '+8.2%',
    },
    {
      'title': 'Room Occupancy Report',
      'subtitle': 'Monitor room availability',
      'icon': Icons.meeting_room_outlined,
      'color': Color(0xFF7C3AED),
      'value': '73% Occupied',
      'change': '88 / 120 Rooms',
    },
    {
      'title': 'Payment Summary',
      'subtitle': 'View received and pending payments',
      'icon': Icons.payments_outlined,
      'color': Color(0xFFF59E0B),
      'value': 'Rs. 7,20,000',
      'change': 'Rs. 1,30,000 Pending',
    },
    {
      'title': 'Complaints Summary',
      'subtitle': 'Review hostel complaints',
      'icon': Icons.report_problem_outlined,
      'color': Color(0xFFDC2626),
      'value': '24 Complaints',
      'change': '18 Resolved',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Reports & Analytics',
            subtitle: 'Monitor hostel performance and financial reports',
            userName: 'Owner',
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
                  const Text(
                    'Performance Overview',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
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
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reports Dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Analyze revenue, admissions, occupancy and payments.',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 550;

          final filter = DropdownButtonFormField<String>(
            initialValue: selectedPeriod,
            decoration: const InputDecoration(
              labelText: 'Report Period',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            items:
                [
                  'This Week',
                  'This Month',
                  'Last Month',
                  'Last 3 Months',
                  'This Year',
                ].map((period) {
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
                  content: Text('Export functionality will be added later.'),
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
            final report = reports[index];

            return _reportCard(report);
          },
        );
      },
    );
  }

  Widget _reportCard(Map<String, dynamic> report) {
    final color = report['color'] as Color;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(report['icon'] as IconData, color: color, size: 23),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_outward,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ],
          ),
          Text(
            report['value'],
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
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

  Widget _buildRevenueSection() {
    final months = [
      {'month': 'Jan', 'value': 0.45},
      {'month': 'Feb', 'value': 0.60},
      {'month': 'Mar', 'value': 0.50},
      {'month': 'Apr', 'value': 0.75},
      {'month': 'May', 'value': 0.65},
      {'month': 'Jun', 'value': 0.90},
    ];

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
            'Monthly Revenue Overview',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sample revenue comparison',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: months.map((item) {
                final value = item['value'] as double;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${(value * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: value,
                              widthFactor: 0.65,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.secondary,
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
            'Payment Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 22),
          _paymentRow(
            'Received Payments',
            'Rs. 7,20,000',
            AppColors.success,
            0.85,
          ),
          const SizedBox(height: 20),
          _paymentRow(
            'Pending Payments',
            'Rs. 1,30,000',
            AppColors.warning,
            0.15,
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
            backgroundColor: AppColors.background,
            color: color,
          ),
        ),
      ],
    );
  }
}
