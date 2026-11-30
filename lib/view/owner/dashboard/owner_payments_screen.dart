import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/hero_banner.dart';

class OwnerPaymentsScreen extends StatefulWidget {
  const OwnerPaymentsScreen({super.key});

  @override
  State<OwnerPaymentsScreen> createState() => _OwnerPaymentsScreenState();
}

class _OwnerPaymentsScreenState extends State<OwnerPaymentsScreen> {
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

          final totalRevenue = store.monthlyRevenue;
          final assignedStudents = store.students
              .where((s) => s.roomId != null)
              .toList();

          return Column(
            children: [
              AppHeader(
                title: 'Payments & Rent',
                subtitle: 'Track monthly rent collection',
                userName: store.ownerName,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary banner
                      HeroBanner(
                        eyebrow: 'Rent collection',
                        title: formatRs(totalRevenue),
                        subtitle: 'Total expected revenue (this month)',
                        stats: [
                          HeroStat('${assignedStudents.length}', 'Assigned'),
                          HeroStat('${assignedStudents.length}', 'Paid'),
                          const HeroStat('0', 'Pending'),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Row(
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
                          const Text(
                            'Student Rent Status',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (assignedStudents.isEmpty)
                        const Center(
                          child: Text(
                            'No students assigned to rooms yet.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      else
                        // List of students and their rent
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: assignedStudents.length,
                          itemBuilder: (context, index) {
                            final student = assignedStudents[index];
                            final room = store.roomById(student.roomId);
                            final rent = room?.rentPerBed ?? 0;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: AppDecor.card(radius: 14),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 10,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.primary.withValues(
                                    alpha: 0.1,
                                  ),
                                  child: const Icon(
                                    Icons.person,
                                    color: AppColors.primary,
                                  ),
                                ),
                                title: Text(
                                  student.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  'Room ${room?.number ?? 'N/A'} • Rent: ${formatRs(rent)}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: const Text(
                                        'PAID',
                                        style: TextStyle(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.check_circle_outline,
                                        color: AppColors.textSecondary,
                                      ),
                                      tooltip: 'Mark as Unpaid (Coming Soon)',
                                      onPressed: () {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Payment tracking will be added later.',
                                                ),
                                              ),
                                            );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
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
}
