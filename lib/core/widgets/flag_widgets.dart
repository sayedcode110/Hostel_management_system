import 'package:flutter/material.dart';

import '../../controllers/owner/hostel_store.dart';
import '../../models/student_model.dart';
import '../constants/app_colors.dart';

final HostelStore _store = HostelStore.instance;

RoundedRectangleBorder get _shape =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));

/// Small red chip: "Flagged" / "Flagged (2)". Tap opens the details dialog.
/// Shows nothing if the student has no flags.
class FlagBadge extends StatelessWidget {
  final Student student;
  const FlagBadge({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final count = _store.flagsFor(student).length;
        if (count == 0) return const SizedBox.shrink();

        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => showFlagDetailsDialog(context, student),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.flag, size: 14, color: AppColors.error),
                const SizedBox(width: 4),
                Text(
                  count == 1 ? 'Flagged' : 'Flagged ($count)',
                  style: const TextStyle(
                    color: AppColors.error,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Red warning box listing every flag on a CNIC (from all hostels).
/// Shows nothing unless the CNIC is a full 13 digits AND has flags.
class CnicFlagWarning extends StatelessWidget {
  final String cnic;
  const CnicFlagWarning({super.key, required this.cnic});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final list = _store.flagsForCnic(cnic);
        if (list.isEmpty) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Warning: flagged by ${list.length} hostel(s)',
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              for (final f in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '• ${f.hostelId == _store.hostelId ? 'Your hostel' : f.hostelName}: '
                    '${f.category} - ${f.reason}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Lists every flag on this student's CNIC, from all hostels.
Future<void> showFlagDetailsDialog(BuildContext context, Student student) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => ListenableBuilder(
      listenable: _store,
      builder: (ctx, _) {
        final list = _store.flagsFor(student);
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: _shape,
          title: Text('Flags • ${student.fullName}'),
          content: SizedBox(
            width: 420,
            child: list.isEmpty
                ? const Text('No flags on this student.')
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (_, i) {
                      final f = list[i];
                      final mine = f.hostelId == _store.hostelId;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${f.category} • ${mine ? 'Your hostel' : f.hostelName}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(f.reason),
                          const SizedBox(height: 4),
                          Text(
                            formatDate(f.flaggedAt),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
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

/// Flag a student, or view / remove this hostel's existing flag.
Future<void> showFlagStudentDialog(
  BuildContext context,
  Student student,
) async {
  final own = _store.ownFlagFor(student);

  // Already flagged by this hostel: show it and offer to remove it.
  if (own != null) {
    final remove = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _shape,
        title: Text('${student.fullName} is flagged'),
        content: Text('${own.category}\n\n${own.reason}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove flag'),
          ),
        ],
      ),
    );
    if (remove == true) {
      try {
        await _store.removeFlag(student);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Flag removed')));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Could not remove flag: $e')));
        }
      }
    }
    return;
  }

  final reasonCtrl = TextEditingController();
  String category = flagCategories.first;
  String? errorText;
  bool saving = false;

  final saved = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        Future<void> submit() async {
          setLocal(() {
            errorText = null;
            saving = true;
          });
          try {
            final err = await _store.flagStudent(
              student: student,
              category: category,
              reason: reasonCtrl.text,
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
              errorText = 'Could not save flag: $e';
              saving = false;
            });
          }
        }

        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: _shape,
          title: Text('Flag ${student.fullName}'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Other hostels will see this warning when this CNIC '
                    'is used. Only flag with a genuine reason.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: flagCategories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setLocal(() => category = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: reasonCtrl,
                    maxLines: 3,
                    onChanged: (_) => setLocal(() => errorText = null),
                    decoration: InputDecoration(
                      labelText: 'Reason',
                      hintText: 'e.g. Left without paying 2 months rent',
                      border: const OutlineInputBorder(),
                      errorText: errorText,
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
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: saving ? null : submit,
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Flag student'),
            ),
          ],
        );
      },
    ),
  );

  reasonCtrl.dispose();

  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Student flagged')));
  }
}
