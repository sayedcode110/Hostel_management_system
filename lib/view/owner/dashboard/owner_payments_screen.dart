import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../models/student_model.dart';

class OwnerPaymentsScreen extends StatefulWidget {
  const OwnerPaymentsScreen({super.key});

  @override
  State<OwnerPaymentsScreen> createState() => _OwnerPaymentsScreenState();
}

class _OwnerPaymentsScreenState extends State<OwnerPaymentsScreen> {
  final HostelStore store = HostelStore.instance;

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------- Add payment dialog ----------
  Future<void> _showAddPaymentDialog(Student student) async {
    final rent = store.rentOf(student);
    final paid = store.paidOf(student);
    final remaining = store.remainingOf(student);

    final amountCtrl = TextEditingController(
      text: remaining > 0 ? '$remaining' : '',
    );
    final noteCtrl = TextEditingController();
    PaymentMethod method = PaymentMethod.cash;
    String? errorText;
    bool saving = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          Future<void> submit() async {
            final amount = int.tryParse(amountCtrl.text.trim()) ?? 0;
            setLocal(() {
              errorText = null;
              saving = true;
            });
            try {
              final err = await store.addPayment(
                student: student,
                amount: amount,
                method: method,
                note: noteCtrl.text,
              );
              if (err != null) {
                setLocal(() {
                  errorText = err;
                  saving = false;
                });
                return;
              }
              if (ctx.mounted) Navigator.pop(ctx, true);
            } catch (e) {
              setLocal(() {
                errorText = 'Could not save payment: $e';
                saving = false;
              });
            }
          }

          final typed = int.tryParse(amountCtrl.text.trim()) ?? 0;
          final leftAfter = (remaining - typed) < 0 ? 0 : remaining - typed;

          return AlertDialog(
            title: Text('Add payment • ${student.fullName}'),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Rent ${formatRs(rent)}  •  Paid ${formatRs(paid)}  •  '
                      'Remaining ${formatRs(remaining)}',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: amountCtrl,
                      autofocus: true,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setLocal(() => errorText = null),
                      decoration: InputDecoration(
                        labelText: 'Amount received',
                        prefixText: 'Rs. ',
                        border: const OutlineInputBorder(),
                        errorText: errorText,
                        helperText: typed > 0 && typed <= remaining
                            ? 'Pending after this: ${formatRs(leftAfter)}'
                            : null,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<PaymentMethod>(
                      value: method,
                      decoration: const InputDecoration(
                        labelText: 'Payment method',
                        border: OutlineInputBorder(),
                      ),
                      items: PaymentMethod.values
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setLocal(() => method = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Note / reference (optional)',
                        hintText: 'e.g. transaction ID',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: saving ? null : submit,
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save payment'),
              ),
            ],
          );
        },
      ),
    );

    amountCtrl.dispose();
    noteCtrl.dispose();

    if (saved == true) _snack('Payment recorded');
  }

  // ---------- Payment history dialog ----------
  Future<void> _showHistoryDialog(Student student) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => ListenableBuilder(
        listenable: store,
        builder: (ctx, _) {
          final list = store.paymentsOf(student.id);
          return AlertDialog(
            title: Text('${student.fullName} • ${store.currentMonthLabel}'),
            content: SizedBox(
              width: 400,
              child: list.isEmpty
                  ? const Text('No payments recorded this month.')
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final p = list[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${formatRs(p.amount)} • ${p.method.label}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            p.note.isEmpty
                                ? formatDate(p.paidAt)
                                : '${formatDate(p.paidAt)} • ${p.note}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: 'Delete payment',
                            onPressed: () async {
                              final ok = await showDialog<bool>(
                                context: ctx,
                                builder: (c) => AlertDialog(
                                  title: const Text('Delete this payment?'),
                                  content: Text(
                                    '${formatRs(p.amount)} will be added back to pending.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(c, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(c, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (ok == true) {
                                try {
                                  await store.deletePayment(p.id);
                                } catch (e) {
                                  _snack('Could not delete payment: $e');
                                }
                              }
                            },
                          ),
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ---------- Status helpers ----------
  (String, Color) _status(Student s) {
    if (store.isFullyPaid(s)) return ('PAID', AppColors.success);
    if (store.isPartial(s)) return ('PARTIAL', Colors.blue);
    return ('PENDING', Colors.orange);
  }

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

          final assignedStudents = store.students
              .where((s) => s.roomId != null)
              .toList();

          return Column(
            children: [
              AppHeader(
                title: 'Payments & Rent',
                subtitle: 'Rent for ${store.currentMonthLabel}',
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
                        title: formatRs(store.collectedRevenue),
                        subtitle:
                            'Collected of ${formatRs(store.monthlyRevenue)} expected '
                            '(${formatRs(store.pendingRevenue)} pending)',
                        stats: [
                          HeroStat('${store.fullyPaidCount}', 'Paid'),
                          HeroStat('${store.partialCount}', 'Partial'),
                          HeroStat('${store.unpaidCount}', 'Pending'),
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
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: assignedStudents.length,
                          itemBuilder: (context, index) {
                            final student = assignedStudents[index];
                            final room = store.roomById(student.roomId);
                            final rent = store.rentOf(student);
                            final paid = store.paidOf(student);
                            final remaining = store.remainingOf(student);
                            final (statusText, statusColor) = _status(student);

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
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    'Room ${room?.number ?? 'N/A'} • Rent: ${formatRs(rent)}\n'
                                    'Paid: ${formatRs(paid)} • Remaining: ${formatRs(remaining)}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        statusText,
                                        style: TextStyle(
                                          color: statusColor,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    IconButton(
                                      icon: const Icon(Icons.receipt_long),
                                      color: AppColors.textSecondary,
                                      tooltip: 'Payment history',
                                      onPressed: () =>
                                          _showHistoryDialog(student),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_card),
                                      color: remaining > 0
                                          ? AppColors.primary
                                          : AppColors.textSecondary,
                                      tooltip: remaining > 0
                                          ? 'Add payment'
                                          : 'Fully paid',
                                      onPressed: remaining > 0
                                          ? () => _showAddPaymentDialog(student)
                                          : null,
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
