import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../layout/admin_layout.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final HostelStore store = HostelStore.instance;

  @override
  void initState() {
    super.initState();
    store.start();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        return AdminLayout(
          selectedIndex: 0,
          title: 'Admin Dashboard',
          subtitle: store.hostelName.isEmpty
              ? 'Hostel overview and daily activity'
              : 'Managing ${store.hostelName}',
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 42),
              const SizedBox(height: 12),
              const Text(
                'Unable to load dashboard',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(store.error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => store.start(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _pageHeading(),
          const SizedBox(height: 20),
          _buildStats(),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 850) {
                return Column(
                  children: [
                    _buildRecentStudents(),
                    const SizedBox(height: 20),
                    _buildRecentPayments(),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildRecentStudents()),
                  const SizedBox(width: 18),
                  Expanded(child: _buildRecentPayments()),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 850) {
                return Column(
                  children: [
                    _buildRoomOverview(),
                    const SizedBox(height: 20),
                    _buildPaymentSummary(),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildRoomOverview()),
                  const SizedBox(width: 18),
                  Expanded(child: _buildPaymentSummary()),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          _buildOccupancy(),
        ],
      ),
    );
  }

  Widget _pageHeading() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dashboard Overview',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                store.hostelName.isEmpty
                    ? 'Your hostel at a glance'
                    : store.hostelName,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Refresh dashboard',
          onPressed: () => store.start(),
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  Widget _buildStats() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1100
            ? 3
            : width >= 550
            ? 2
            : 1;

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: columns == 1 ? 4.2 : 2.6,
          children: [
            _StatCard(
              title: 'Total Students',
              value: '${store.students.length}',
              icon: Icons.people_outline,
              color: const Color(0xFF2563EB),
            ),
            _StatCard(
              title: 'Total Rooms',
              value: '${store.rooms.length}',
              icon: Icons.meeting_room_outlined,
              color: const Color(0xFF7C3AED),
            ),
            _StatCard(
              title: 'Available Beds',
              value: '${store.availableBeds}',
              icon: Icons.bed_outlined,
              color: const Color(0xFF16A34A),
            ),
            _StatCard(
              title: 'Expected Monthly Rent',
              value: formatRs(store.monthlyRevenue),
              icon: Icons.account_balance_wallet_outlined,
              color: const Color(0xFF0891B2),
            ),
            _StatCard(
              title: 'Collected This Month',
              value: formatRs(store.collectedRevenue),
              icon: Icons.payments_outlined,
              color: const Color(0xFF059669),
            ),
            _StatCard(
              title: 'Pending Payments',
              value: formatRs(store.pendingRevenue),
              icon: Icons.pending_actions_outlined,
              color: const Color(0xFFEA580C),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecentStudents() {
    final recent = [...store.students]
      ..sort((a, b) => b.joinDate.compareTo(a.joinDate));

    final students = recent.take(5).toList();

    return _panel(
      title: 'Recent Students',
      icon: Icons.people_outline,
      child: students.isEmpty
          ? _emptyState('No students added yet')
          : Column(
              children: students.map((student) {
                final room = store.roomById(student.roomId);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 19,
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.1,
                        ),
                        child: Text(
                          student.fullName.isEmpty
                              ? '?'
                              : student.fullName[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              student.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              student.contact.isEmpty
                                  ? 'No contact'
                                  : student.contact,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        room?.number ?? 'Unassigned',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildRecentPayments() {
    final payments = [...store.payments]
      ..sort((a, b) => b.paidAt.compareTo(a.paidAt));

    final recentPayments = payments.take(5).toList();

    return _panel(
      title: 'Recent Payments',
      icon: Icons.payments_outlined,
      child: recentPayments.isEmpty
          ? _emptyState('No payment records found')
          : Column(
              children: recentPayments.map((payment) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 19,
                        backgroundColor: Color(0xFFE0F2FE),
                        child: Icon(
                          Icons.receipt_long_outlined,
                          size: 19,
                          color: Color(0xFF0284C7),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _studentName(payment.studentId),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${payment.method.label} • ${formatDate(payment.paidAt)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatRs(payment.amount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  String _studentName(String id) {
    for (final student in store.students) {
      if (student.id == id) return student.fullName;
    }
    return 'Unknown Student';
  }

  Widget _buildRoomOverview() {
    final rooms = store.rooms.take(6).toList();

    return _panel(
      title: 'Room Overview',
      icon: Icons.meeting_room_outlined,
      child: rooms.isEmpty
          ? _emptyState('No rooms added to this hostel')
          : Column(
              children: rooms.map((room) {
                final occupied = store.occupantsOf(room.id).length;
                final free = store.freeBeds(room);
                final ratio = room.capacity == 0
                    ? 0.0
                    : (occupied / room.capacity).clamp(0.0, 1.0);

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Room ${room.number}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '$occupied / ${room.capacity} occupied',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$free free',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: free > 0 ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation(
                            AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildPaymentSummary() {
    return _panel(
      title: 'Payment Summary',
      icon: Icons.account_balance_wallet_outlined,
      child: Column(
        children: [
          _summaryRow('Expected Rent', formatRs(store.monthlyRevenue)),
          const Divider(height: 24),
          _summaryRow(
            'Collected',
            formatRs(store.collectedRevenue),
            valueColor: Colors.green,
          ),
          const Divider(height: 24),
          _summaryRow(
            'Pending',
            formatRs(store.pendingRevenue),
            valueColor: Colors.deepOrange,
          ),
          const Divider(height: 24),
          _summaryRow('Fully Paid Students', '${store.fullyPaidCount}'),
          const Divider(height: 24),
          _summaryRow('Partially Paid', '${store.partialCount}'),
          const Divider(height: 24),
          _summaryRow('Unpaid Students', '${store.unpaidCount}'),
        ],
      ),
    );
  }

  Widget _buildOccupancy() {
    final occupancy = store.occupancyRate.clamp(0.0, 1.0);

    return _panel(
      title: 'Hostel Occupancy',
      icon: Icons.donut_large_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _occupancyValue('Total Capacity', '${store.totalBeds}'),
              ),
              Expanded(
                child: _occupancyValue(
                  'Occupied Beds',
                  '${store.occupiedBeds}',
                ),
              ),
              Expanded(
                child: _occupancyValue(
                  'Available Beds',
                  '${store.availableBeds}',
                ),
              ),
              Expanded(
                child: _occupancyValue(
                  'Occupancy',
                  '${(occupancy * 100).toStringAsFixed(1)}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: occupancy,
              minHeight: 12,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _occupancyValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _panel({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: AppColors.primary),
              const SizedBox(width: 9),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const Divider(height: 26),
          child,
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 32,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
