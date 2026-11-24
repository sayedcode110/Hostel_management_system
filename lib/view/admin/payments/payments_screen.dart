import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedStatus = 'All';

  final List<Map<String, String>> payments = [
    {
      'id': 'PAY-001',
      'student': 'Ali Ahmed',
      'room': 'A-101',
      'amount': '12,000',
      'date': '20 Nov 2026',
      'method': 'Bank Transfer',
      'status': 'Paid',
    },
    {
      'id': 'PAY-002',
      'student': 'Hassan Raza',
      'room': 'B-205',
      'amount': '18,000',
      'date': '21 Nov 2026',
      'method': 'Cash',
      'status': 'Pending',
    },
    {
      'id': 'PAY-003',
      'student': 'Usman Khan',
      'room': 'C-103',
      'amount': '12,000',
      'date': '15 Nov 2026',
      'method': 'Online',
      'status': 'Overdue',
    },
    {
      'id': 'PAY-004',
      'student': 'Ahmed Ali',
      'room': 'A-204',
      'amount': '15,000',
      'date': '23 Nov 2026',
      'method': 'Cash',
      'status': 'Paid',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredPayments = payments.where((payment) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          payment['student']!.toLowerCase().contains(query) ||
          payment['id']!.toLowerCase().contains(query);

      final matchesStatus =
          selectedStatus == 'All' || payment['status'] == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Payments Management',
            subtitle: 'Track and manage student hostel payments',
            userName: 'Admin',
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment Overview',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 20),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth > 750
                          ? 4
                          : constraints.maxWidth > 450
                          ? 2
                          : 1;

                      return GridView.count(
                        crossAxisCount: columns,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.8,
                        children: [
                          _summaryCard(
                            'Total Payments',
                            'Rs. 57,000',
                            Icons.account_balance_wallet_outlined,
                            AppColors.primary,
                          ),
                          _summaryCard(
                            'Paid',
                            'Rs. 27,000',
                            Icons.check_circle_outline,
                            AppColors.success,
                          ),
                          _summaryCard(
                            'Pending',
                            'Rs. 18,000',
                            Icons.pending_actions_outlined,
                            AppColors.warning,
                          ),
                          _summaryCard(
                            'Overdue',
                            'Rs. 12,000',
                            Icons.warning_amber_outlined,
                            AppColors.error,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'All Transactions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: searchController,
                          onChanged: (value) {
                            setState(() {
                              searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Search by student or payment ID...',
                            prefixIcon: const Icon(Icons.search),
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 8,
                            children: [
                              _filterChip('All'),
                              _filterChip('Paid'),
                              _filterChip('Pending'),
                              _filterChip('Overdue'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: filteredPayments.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(35),
                            child: Center(child: Text('No payments found')),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 25,
                              headingRowColor: WidgetStateProperty.all(
                                AppColors.background,
                              ),
                              columns: const [
                                DataColumn(label: Text('Payment ID')),
                                DataColumn(label: Text('Student')),
                                DataColumn(label: Text('Room')),
                                DataColumn(label: Text('Amount')),
                                DataColumn(label: Text('Date')),
                                DataColumn(label: Text('Method')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Details')),
                              ],
                              rows: filteredPayments.map((payment) {
                                return DataRow(
                                  cells: [
                                    DataCell(Text(payment['id']!)),
                                    DataCell(
                                      Text(
                                        payment['student']!,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(payment['room']!)),
                                    DataCell(Text('Rs. ${payment['amount']}')),
                                    DataCell(Text(payment['date']!)),
                                    DataCell(Text(payment['method']!)),
                                    DataCell(_statusBadge(payment['status']!)),
                                    DataCell(
                                      IconButton(
                                        onPressed: () {
                                          _showPaymentDetails(context, payment);
                                        },
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    'Showing ${filteredPayments.length} of ${payments.length} transactions',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 27),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String status) {
    final isSelected = selectedStatus == status;

    return ChoiceChip(
      label: Text(status),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          selectedStatus = status;
        });
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
      ),
    );
  }

  Widget _statusBadge(String status) {
    final color = switch (status) {
      'Paid' => AppColors.success,
      'Overdue' => AppColors.error,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showPaymentDetails(BuildContext context, Map<String, String> payment) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Payment Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Payment ID: ${payment['id']}'),
              const SizedBox(height: 10),
              Text('Student: ${payment['student']}'),
              const SizedBox(height: 10),
              Text('Room: ${payment['room']}'),
              const SizedBox(height: 10),
              Text('Amount: Rs. ${payment['amount']}'),
              const SizedBox(height: 10),
              Text('Date: ${payment['date']}'),
              const SizedBox(height: 10),
              Text('Method: ${payment['method']}'),
              const SizedBox(height: 10),
              Text('Status: ${payment['status']}'),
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
}
