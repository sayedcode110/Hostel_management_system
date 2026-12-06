import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../layout/admin_layout.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final HostelStore store = HostelStore.instance;
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedStatus = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return AdminLayout(
          selectedIndex: 4,
          title: 'Payments Management',
          subtitle: 'Track and manage hostel payments',
          userName: store.ownerName,
          hostelName: store.hostelName,
          child: _buildContent(),
        );
      },
    );
  }

  Widget _buildContent() {
    if (store.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (store.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            store.error!,
            style: const TextStyle(color: AppColors.error),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final payments = store.payments.where((payment) {
      final student = store.students
          .where((student) => student.id == payment.studentId)
          .firstOrNull;

      final studentName = student?.fullName ?? 'Unknown Student';
      final room = payment.roomId == null
          ? null
          : store.roomById(payment.roomId!);
      final roomNumber = room?.number.toString() ?? 'Not assigned';

      final query = searchQuery.toLowerCase();

      final matchesSearch =
          payment.id.toLowerCase().contains(query) ||
          studentName.toLowerCase().contains(query) ||
          roomNumber.toLowerCase().contains(query);

      final matchesStatus = selectedStatus == 'All' || selectedStatus == 'Paid';

      return matchesSearch && matchesStatus;
    }).toList();

    payments.sort((a, b) => b.paidAt.compareTo(a.paidAt));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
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
              final columns = constraints.maxWidth > 850
                  ? 4
                  : constraints.maxWidth > 500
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
                    'Monthly Rent',
                    _formatRs(store.monthlyRevenue),
                    Icons.account_balance_wallet_outlined,
                    AppColors.primary,
                  ),
                  _summaryCard(
                    'Collected',
                    _formatRs(store.collectedRevenue),
                    Icons.check_circle_outline,
                    AppColors.success,
                  ),
                  _summaryCard(
                    'Pending',
                    _formatRs(store.pendingRevenue),
                    Icons.pending_actions_outlined,
                    AppColors.warning,
                  ),
                  _summaryCard(
                    'Transactions',
                    store.payments.length.toString(),
                    Icons.receipt_long_outlined,
                    AppColors.primaryDark,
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
                    hintText: 'Search by student, room or payment ID...',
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
                    children: [_filterChip('All'), _filterChip('Paid')],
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
            child: payments.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(35),
                    child: Center(child: Text('No payment transactions found')),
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
                      rows: payments.map((payment) {
                        final student = store.students
                            .where((student) => student.id == payment.studentId)
                            .firstOrNull;

                        final room = payment.roomId == null
                            ? null
                            : store.roomById(payment.roomId!);

                        return DataRow(
                          cells: [
                            DataCell(Text(payment.id)),
                            DataCell(
                              Text(
                                student?.fullName ?? 'Unknown Student',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(room?.number.toString() ?? 'Not assigned'),
                            ),
                            DataCell(Text(_formatRs(payment.amount))),
                            DataCell(Text(_formatDate(payment.paidAt))),
                            DataCell(Text(payment.method.label)),
                            DataCell(_statusBadge('Paid')),
                            DataCell(
                              IconButton(
                                onPressed: () {
                                  _showPaymentDetails(payment);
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
            'Showing ${payments.length} of ${store.payments.length} transactions',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: const TextStyle(
          color: AppColors.success,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _formatRs(num amount) {
    return 'Rs. ${amount.toStringAsFixed(0)}';
  }

  String _formatDate(DateTime date) {
    const months = [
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _showPaymentDetails(PaymentRecord payment) {
    final student = store.students
        .where((student) => student.id == payment.studentId)
        .firstOrNull;

    final room = payment.roomId == null
        ? null
        : store.roomById(payment.roomId!);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Payment Details'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Payment ID', payment.id),
              _detailRow('Student', student?.fullName ?? 'Unknown Student'),
              _detailRow('Room', room?.number.toString() ?? 'Not assigned'),
              _detailRow('Amount', _formatRs(payment.amount)),
              _detailRow('Date', _formatDate(payment.paidAt)),
              _detailRow('Method', payment.method.label),
              _detailRow('Month', payment.month),
              _detailRow(
                'Note',
                payment.note.isEmpty ? 'No note' : payment.note,
              ),
              _detailRow('Status', 'Paid'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              '$title:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
