import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../models/room_model.dart';
import '../../../models/student_model.dart';

class OwnerRoomsScreen extends StatefulWidget {
  const OwnerRoomsScreen({super.key});

  @override
  State<OwnerRoomsScreen> createState() => _OwnerRoomsScreenState();
}

class _OwnerRoomsScreenState extends State<OwnerRoomsScreen> {
  final HostelStore store = HostelStore.instance;

  String filter = 'All'; // All, Available, Full

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  List<Room> get _filtered {
    return store.rooms.where((r) {
      final free = store.freeBeds(r);
      if (filter == 'Available') return free > 0;
      if (filter == 'Full') return free <= 0;
      return true;
    }).toList();
  }

  RoundedRectangleBorder get _dialogShape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));

  InputDecoration _dropdownDecoration({IconData? icon}) {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.fieldFill,
      prefixIcon: icon == null ? null : Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }

  ButtonStyle get _primaryButton => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );

  // ------------------------------------------------------------------
  // Add room
  // ------------------------------------------------------------------
  void _showAddRoomDialog() {
    final number = TextEditingController();
    final floor = TextEditingController(text: '1');
    final rent = TextEditingController();
    int capacity = 2;
    String? error;
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: _dialogShape,
              title: const Text(
                'Add New Room',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'Room Number',
                              hint: 'e.g. 105',
                              controller: number,
                              prefixIcon: Icons.meeting_room_outlined,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: CustomTextField(
                              label: 'Floor',
                              hint: 'e.g. 1',
                              controller: floor,
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.layers_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Beds in Room',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: capacity,
                        isExpanded: true,
                        decoration: _dropdownDecoration(
                          icon: Icons.bed_outlined,
                        ),
                        items: [1, 2, 3, 4, 5, 6]
                            .map(
                              (c) => DropdownMenuItem<int>(
                                value: c,
                                child: Text('$c bed${c > 1 ? 's' : ''}'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => capacity = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Monthly Rent per Bed (Rs.)',
                        hint: 'e.g. 6500',
                        controller: rent,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.payments_outlined,
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            error!,
                            style: const TextStyle(
                              color: AppColors.error,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: _primaryButton,
                  onPressed: saving
                      ? null
                      : () async {
                          final floorValue = int.tryParse(floor.text.trim());
                          final rentValue = int.tryParse(rent.text.trim());

                          if (number.text.trim().isEmpty ||
                              floorValue == null ||
                              rentValue == null) {
                            setDialogState(() {
                              error = 'Enter a room number, a floor and a rent amount.';
                            });
                            return;
                          }

                          setDialogState(() {
                            saving = true;
                            error = null;
                          });

                          try {
                            final ok = await store.addRoom(
                              number: number.text.trim(),
                              floor: floorValue,
                              capacity: capacity,
                              rentPerBed: rentValue,
                            );

                            if (!dialogCtx.mounted) return;

                            if (!ok) {
                              setDialogState(() {
                                saving = false;
                                error =
                                    'A room with this number already exists.';
                              });
                              return;
                            }

                            Navigator.pop(dialogCtx);
                            _snack('Room added successfully');
                          } catch (e) {
                            if (!dialogCtx.mounted) return;
                            setDialogState(() {
                              saving = false;
                              error = 'Could not save room: $e';
                            });
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Add Room'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // Student full details (opened with the eye button)
  // ------------------------------------------------------------------

  /// Shows "—" for empty / missing values.
  String _val(Object? v) {
    final t = v?.toString().trim() ?? '';
    return (t.isEmpty || t == 'null') ? '—' : t;
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showStudentDetails(Student s, Room room) {
    final name = _val(s.fullName);
    final initial = name == '—' ? '?' : name[0].toUpperCase();

    showDialog(
      context: context,
      builder: (dCtx) {
        // Rebuilds live if payments change while the dialog is open.
        return ListenableBuilder(
          listenable: store,
          builder: (ctx, _) {
            final payments =
                store.payments.where((p) => p.studentId == s.id).toList()
                  ..sort((a, b) => b.paidAt.compareTo(a.paidAt));
            final totalPaid = payments.fold<int>(0, (sum, p) => sum + p.amount);

            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: _dialogShape,
              contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.12,
                            ),
                            child: Text(
                              initial,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'S/O ${_val(s.fatherName)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Close',
                            onPressed: () => Navigator.pop(dCtx),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: AppColors.border),

                      _detailRow(Icons.person_outline, 'Full name', name),
                      _detailRow(
                        Icons.family_restroom_outlined,
                        'Father name',
                        _val(s.fatherName),
                      ),
                      _detailRow(
                        Icons.phone_outlined,
                        'Contact no',
                        _val(s.contact),
                      ),
                      _detailRow(Icons.badge_outlined, 'CNIC', _val(s.cnic)),
                      _detailRow(
                        Icons.home_outlined,
                        'Address',
                        _val(s.address),
                      ),
                      _detailRow(
                        Icons.meeting_room_outlined,
                        'Room',
                        'Room ${room.number}  •  Floor ${room.floor}  •  ${room.typeLabel}',
                      ),
                      _detailRow(
                        Icons.payments_outlined,
                        'Monthly rent',
                        formatRs(room.rentPerBed),
                      ),
                      _detailRow(
                        Icons.event_outlined,
                        'Joined on',
                        formatDate(s.joinDate),
                      ),

                      const SizedBox(height: 8),
                      const Divider(color: AppColors.border),
                      const SizedBox(height: 8),

                      // Payment history
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Payment history',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            'Total paid: ${formatRs(totalPaid)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (payments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            'No payments recorded yet.',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        ...payments
                            .take(5)
                            .map(
                              (p) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline,
                                      size: 18,
                                      color: AppColors.success,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        '${formatDate(p.paidAt)}  •  ${p.method.label}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      formatRs(p.amount),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dCtx),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // Manage room (see who lives here, add / remove students)
  // ------------------------------------------------------------------
  void _showManageDialog(Room room) {
    String? selectedStudentId;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return ListenableBuilder(
              listenable: store,
              builder: (ctx2, _) {
                final occupants = store.occupantsOf(room.id);
                final free = store.freeBeds(room);
                final unassigned = store.unassignedStudents;

                // If the selected student is no longer in the list, reset it.
                if (selectedStudentId != null &&
                    !unassigned.any((s) => s.id == selectedStudentId)) {
                  selectedStudentId = null;
                }

                return AlertDialog(
                  backgroundColor: AppColors.surface,
                  shape: _dialogShape,
                  title: Text(
                    'Room ${room.number}  •  Floor ${room.floor}  •  ${room.typeLabel}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  content: SizedBox(
                    width: 500,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${occupants.length} of ${room.capacity} beds occupied  •  ${formatRs(room.rentPerBed)} per bed',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Students in this room',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (occupants.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                'No students assigned yet.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          else
                            ...occupants.map(
                              (s) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.person_outline,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            s.fullName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            "S/O ${s.fatherName}  •  ${s.contact}",
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // 👁 View full student details
                                    IconButton(
                                      tooltip: 'View full details',
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        color: AppColors.primary,
                                      ),
                                      onPressed: () =>
                                          _showStudentDetails(s, room),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove from room',
                                      icon: const Icon(
                                        Icons.logout_rounded,
                                        color: AppColors.error,
                                      ),
                                      onPressed: () async {
                                        try {
                                          await store.assignRoom(s.id, null);
                                        } catch (e) {
                                          _snack('Could not update: $e');
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          const SizedBox(height: 14),
                          const Divider(color: AppColors.border),
                          const SizedBox(height: 10),
                          if (free <= 0)
                            const Text(
                              'This room is full.',
                              style: TextStyle(color: AppColors.error),
                            )
                          else if (unassigned.isEmpty)
                            const Text(
                              'No unassigned students. Add a new student from the Students page.',
                              style: TextStyle(color: AppColors.textSecondary),
                            )
                          else ...[
                            const Text(
                              'Add a student to this room',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: selectedStudentId,
                                    isExpanded: true,
                                    hint: const Text('Select student'),
                                    decoration: _dropdownDecoration(),
                                    items: unassigned
                                        .map(
                                          (s) => DropdownMenuItem<String>(
                                            value: s.id,
                                            child: Text(
                                              '${s.fullName} (S/O ${s.fatherName})',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      setDialogState(
                                        () => selectedStudentId = value,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  style: _primaryButton.copyWith(
                                    padding: const WidgetStatePropertyAll(
                                      EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 18,
                                      ),
                                    ),
                                  ),
                                  onPressed: selectedStudentId == null
                                      ? null
                                      : () async {
                                          final id = selectedStudentId!;
                                          try {
                                            final ok = await store.assignRoom(
                                              id,
                                              room.id,
                                            );
                                            if (!ok) {
                                              _snack('This room is full.');
                                            }
                                          } catch (e) {
                                            _snack('Could not assign: $e');
                                          }
                                          if (!dialogCtx.mounted) return;
                                          setDialogState(
                                            () => selectedStudentId = null,
                                          );
                                        },
                                  child: const Text('Assign'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: occupants.isNotEmpty
                          ? null
                          : () async {
                              try {
                                final ok = await store.deleteRoom(room.id);
                                if (!dialogCtx.mounted) return;
                                if (!ok) {
                                  _snack('Room still has students.');
                                  return;
                                }
                                Navigator.pop(dialogCtx);
                                _snack('Room deleted');
                              } catch (e) {
                                _snack('Could not delete room: $e');
                              }
                            },
                      child: Text(
                        'Delete Room',
                        style: TextStyle(
                          color: occupants.isNotEmpty
                              ? AppColors.textSecondary
                              : AppColors.error,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      child: const Text('Close'),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------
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

          final rooms = _filtered;

          return Column(
            children: [
              AppHeader(
                title: 'Rooms',
                subtitle: 'See which student is living in which room',
                userName: store.ownerName,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeroBanner(
                        eyebrow: 'Room management',
                        title: 'Rooms',
                        subtitle: 'See which student is living in which room',
                        stats: [
                          HeroStat('${store.rooms.length}', 'Total'),
                          HeroStat('${store.fullRooms}', 'Full'),
                          HeroStat('${store.availableBeds}', 'Beds free'),
                          HeroStat(
                            '${(store.occupancyRate * 100).round()}%',
                            'Occupancy',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: AppDecor.card(radius: 18),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final label in const [
                              'All',
                              'Available',
                              'Full',
                            ])
                              ChoiceChip(
                                label: Text(label),
                                selected: filter == label,
                                selectedColor: AppColors.primary,
                                backgroundColor: AppColors.surface,
                                showCheckmark: false,
                                labelStyle: TextStyle(
                                  color: filter == label
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                                side: BorderSide(
                                  color: filter == label
                                      ? AppColors.primary
                                      : AppColors.border,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                onSelected: (_) =>
                                    setState(() => filter = label),
                              ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 18,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: _showAddRoomDialog,
                              icon: const Icon(Icons.add),
                              label: const Text('Add Room'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (rooms.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 50),
                          child: EmptyState(
                            icon: Icons.meeting_room_outlined,
                            title: 'No rooms found',
                            message: 'Change the filter or add a new room.',
                          ),
                        )
                      else
                        LayoutBuilder(
                          builder: (context, constraints) {
                            const spacing = 18.0;
                            final columns = constraints.maxWidth > 1100
                                ? 3
                                : constraints.maxWidth > 700
                                ? 2
                                : 1;
                            final cardWidth =
                                (constraints.maxWidth -
                                    spacing * (columns - 1)) /
                                columns;

                            return Wrap(
                              spacing: spacing,
                              runSpacing: spacing,
                              children: rooms
                                  .map((room) => _roomCard(room, cardWidth))
                                  .toList(),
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

  Widget _roomCard(Room room, double width) {
    final occupants = store.occupantsOf(room.id);
    final free = store.freeBeds(room);
    final isFull = free <= 0;
    final color = isFull ? AppColors.error : AppColors.success;

    return SizedBox(
      width: width,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showManageDialog(room),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: AppDecor.card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.meeting_room_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Room ${room.number}',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            'Floor ${room.floor}  •  ${room.typeLabel}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: isFull ? 'Full' : '$free free',
                      color: color,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${occupants.length}/${room.capacity} beds occupied',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${formatRs(room.rentPerBed)}/bed',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: room.capacity == 0
                        ? 0
                        : (occupants.length / room.capacity).clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: color.withValues(alpha: 0.12),
                    color: color,
                  ),
                ),
                const SizedBox(height: 14),
                if (occupants.isEmpty)
                  const Text(
                    'No students assigned',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  )
                else
                  ...occupants.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              s.fullName,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            s.contact,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Tap to manage  →',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
