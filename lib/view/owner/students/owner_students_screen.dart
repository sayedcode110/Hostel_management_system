import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../core/widgets/custom_textfield.dart';
import '../../../core/widgets/flag_widgets.dart';
import '../../../models/student_model.dart';

class OwnerStudentsScreen extends StatefulWidget {
  const OwnerStudentsScreen({super.key});

  @override
  State<OwnerStudentsScreen> createState() => _OwnerStudentsScreenState();
}

class _OwnerStudentsScreenState extends State<OwnerStudentsScreen> {
  final HostelStore store = HostelStore.instance;
  final TextEditingController _searchController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String query = '';
  String filter = 'All'; // All, Assigned, Not Assigned, Flagged

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Student> get _filtered {
    final q = query.trim().toLowerCase();
    final list = store.students.where((s) {
      final room = store.roomById(s.roomId);
      final matchesQuery =
          q.isEmpty ||
          s.fullName.toLowerCase().contains(q) ||
          s.fatherName.toLowerCase().contains(q) ||
          s.contact.contains(q) ||
          (room?.number.contains(q) ?? false);
      final matchesFilter =
          filter == 'All' ||
          (filter == 'Assigned' && s.roomId != null) ||
          (filter == 'Not Assigned' && s.roomId == null) ||
          (filter == 'Flagged' && store.isFlagged(s));
      return matchesQuery && matchesFilter;
    }).toList();

    // Newest students first (Firestore returns them in no fixed order).
    list.sort((a, b) => b.joinDate.compareTo(a.joinDate));
    return list;
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  RoundedRectangleBorder get _dialogShape =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));

  ButtonStyle get _primaryButton => ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  );

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: AppColors.fieldFill,
      prefixIcon: const Icon(Icons.meeting_room_outlined),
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

  Widget _dialogTitle(String text) => Text(
    text,
    style: const TextStyle(
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
  );

  // ------------------------------------------------------------------
  // Add student
  // ------------------------------------------------------------------
  void _showAddStudentDialog() {
    final firstName = TextEditingController();
    final surname = TextEditingController();
    final fatherName = TextEditingController();
    final contact = TextEditingController();
    final cnic = TextEditingController();
    final address = TextEditingController();
    String? selectedRoomId;
    String? error;
    bool saving = false;
    Uint8List? photoBytes;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final freeRooms = store.roomsWithFreeBeds;

            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: _dialogShape,
              title: _dialogTitle('Add New Student'),
              content: SizedBox(
                width: 560,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ---------------- Photo picker ----------------
                      Center(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 46,
                              backgroundColor: AppColors.primaryLight,
                              backgroundImage: photoBytes != null
                                  ? MemoryImage(photoBytes!)
                                  : null,
                              child: photoBytes == null
                                  ? const Icon(
                                      Icons.person,
                                      size: 46,
                                      color: AppColors.primary,
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: saving
                                  ? null
                                  : () async {
                                      final XFile? image = await _picker
                                          .pickImage(
                                            source: ImageSource.gallery,
                                            imageQuality: 70,
                                            maxWidth: 800,
                                          );
                                      if (image == null) return;
                                      final bytes = await image.readAsBytes();
                                      if (!dialogCtx.mounted) return;
                                      setDialogState(() => photoBytes = bytes);
                                    },
                              icon: const Icon(Icons.photo_library_outlined),
                              label: Text(
                                photoBytes == null
                                    ? 'Select Photo'
                                    : 'Change Photo',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'First Name',
                              hint: 'e.g. Ali',
                              controller: firstName,
                              prefixIcon: Icons.person_outline,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: CustomTextField(
                              label: 'Surname',
                              hint: 'e.g. Raza',
                              controller: surname,
                              prefixIcon: Icons.badge_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: "Father's Name",
                              hint: "Father's full name",
                              controller: fatherName,
                              prefixIcon: Icons.family_restroom_outlined,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: CustomTextField(
                              label: 'Contact No',
                              hint: '03XX-XXXXXXX',
                              controller: contact,
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icons.phone_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'CNIC / B-Form (optional)',
                        hint: 'XXXXX-XXXXXXX-X',
                        controller: cnic,
                        prefixIcon: Icons.credit_card_outlined,
                      ),
                      // Warning appears as soon as a flagged CNIC is typed
                      ListenableBuilder(
                        listenable: cnic,
                        builder: (_, __) => CnicFlagWarning(cnic: cnic.text),
                      ),
                      const SizedBox(height: 14),
                      CustomTextField(
                        label: 'Home Address (optional)',
                        hint: 'City / full address',
                        controller: address,
                        prefixIcon: Icons.home_outlined,
                      ),
                      const SizedBox(height: 14),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Assign Room',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String?>(
                        initialValue: selectedRoomId,
                        isExpanded: true,
                        decoration: _dropdownDecoration(),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Assign later'),
                          ),
                          ...freeRooms.map(
                            (r) => DropdownMenuItem<String?>(
                              value: r.id,
                              child: Text(
                                'Room ${r.number}  •  Floor ${r.floor}  •  ${store.freeBeds(r)} bed(s) free',
                              ),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setDialogState(() => selectedRoomId = value);
                        },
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
                          if (firstName.text.trim().isEmpty ||
                              surname.text.trim().isEmpty ||
                              fatherName.text.trim().isEmpty ||
                              contact.text.trim().isEmpty) {
                            setDialogState(() {
                              error = 'Please fill first name, surname, father name and contact number.';
                            });
                            return;
                          }

                          setDialogState(() {
                            saving = true;
                            error = null;
                          });

                          try {
                            final ok = await store.addStudent(
                              firstName: firstName.text.trim(),
                              surname: surname.text.trim(),
                              fatherName: fatherName.text.trim(),
                              contact: contact.text.trim(),
                              cnic: cnic.text.trim(),
                              address: address.text.trim(),
                              roomId: selectedRoomId,
                            );

                            if (!dialogCtx.mounted) return;

                            if (!ok) {
                              setDialogState(() {
                                saving = false;
                                error = 'That room is already full.';
                              });
                              return;
                            }

                            Navigator.pop(dialogCtx);
                            _snack('Student added successfully');
                          } catch (e) {
                            if (!dialogCtx.mounted) return;
                            setDialogState(() {
                              saving = false;
                              error = 'Could not save student: $e';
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
                      : const Text('Add Student'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // View details
  // ------------------------------------------------------------------
  void _showDetailsDialog(Student s) {
    final room = store.roomById(s.roomId);

    Widget row(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 130,
              child: Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '-' : value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      );
    }

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: _dialogTitle(s.fullName),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row('First Name', s.firstName),
                row('Surname', s.surname),
                row("Father's Name", s.fatherName),
                row('Contact No', s.contact),
                row('CNIC / B-Form', s.cnic),
                row('Address', s.address),
                row(
                  'Room',
                  room == null
                      ? 'Not assigned'
                      : 'Room ${room.number} (Floor ${room.floor}, ${room.typeLabel})',
                ),
                row('Joined On', formatDate(s.joinDate)),
                // Flags from this and other hostels (matched by CNIC)
                CnicFlagWarning(cnic: s.cnic),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------
  // Change room
  // ------------------------------------------------------------------
  void _showChangeRoomDialog(Student s) {
    String? selectedRoomId = s.roomId;
    String? error;
    bool saving = false;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final options = store.rooms
                .where((r) => store.freeBeds(r) > 0 || r.id == s.roomId)
                .toList();

            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: _dialogShape,
              title: _dialogTitle('Change Room - ${s.fullName}'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String?>(
                      initialValue: selectedRoomId,
                      isExpanded: true,
                      decoration: _dropdownDecoration(),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Not assigned'),
                        ),
                        ...options.map(
                          (r) => DropdownMenuItem<String?>(
                            value: r.id,
                            child: Text(
                              'Room ${r.number}  •  Floor ${r.floor}  •  ${store.freeBeds(r)} free',
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() => selectedRoomId = value);
                      },
                    ),
                    if (error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        error!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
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
                          setDialogState(() {
                            saving = true;
                            error = null;
                          });

                          try {
                            final ok = await store.assignRoom(
                              s.id,
                              selectedRoomId,
                            );

                            if (!dialogCtx.mounted) return;

                            if (!ok) {
                              setDialogState(() {
                                saving = false;
                                error = 'That room is already full.';
                              });
                              return;
                            }

                            Navigator.pop(dialogCtx);
                            _snack('Room updated');
                          } catch (e) {
                            if (!dialogCtx.mounted) return;
                            setDialogState(() {
                              saving = false;
                              error = 'Could not update room: $e';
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
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------------
  // Remove
  // ------------------------------------------------------------------
  void _confirmRemove(Student s) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: _dialogShape,
        title: _dialogTitle('Remove Student?'),
        content: Text(
          'Remove ${s.fullName} from the hostel? Their bed will become available.',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              try {
                await store.removeStudent(s.id);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                _snack('Student removed');
              } catch (e) {
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                _snack('Could not remove student: $e');
              }
            },
            child: const Text('Remove'),
          ),
        ],
      ),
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

          final students = _filtered;
          final assigned = store.students.where((s) => s.roomId != null).length;
          final notAssigned = store.students.length - assigned;

          return Column(
            children: [
              AppHeader(
                title: 'Students',
                subtitle: 'All students living in your hostel and their rooms',
                userName: store.ownerName,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeroBanner(
                        eyebrow: 'Student management',
                        title: 'Students',
                        subtitle: 'All students living in your hostel and their rooms',
                        stats: [
                          HeroStat('${students.length}', 'Shown'),
                          HeroStat('$assigned', 'Assigned'),
                          HeroStat('$notAssigned', 'Not assigned'),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: AppDecor.card(radius: 18),
                        child: Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 340,
                              child: TextField(
                                controller: _searchController,
                                onChanged: (v) => setState(() => query = v),
                                decoration: InputDecoration(
                                  hintText:
                                      'Search name, father name, contact, room',
                                  prefixIcon: const Icon(Icons.search),
                                  filled: true,
                                  fillColor: AppColors.fieldFill,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            for (final label in const [
                              'All',
                              'Assigned',
                              'Not Assigned',
                              'Flagged',
                            ])
                              ChoiceChip(
                                label: Text(label),
                                selected: filter == label,
                                selectedColor: label == 'Flagged'
                                    ? AppColors.error
                                    : AppColors.primary,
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
                                      ? (label == 'Flagged'
                                            ? AppColors.error
                                            : AppColors.primary)
                                      : AppColors.border,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                onSelected: (_) =>
                                    setState(() => filter = label),
                              ),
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
                              onPressed: _showAddStudentDialog,
                              icon: const Icon(Icons.person_add_alt_1_outlined),
                              label: const Text('Add Student'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: AppDecor.card(),
                        child: students.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 50),
                                child: EmptyState(
                                  icon: Icons.people_outline,
                                  title: 'No students found',
                                  message: 'Try a different search or add a new student.',
                                ),
                              )
                            : _buildTable(students),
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

  Widget _buildTable(List<Student> students) {
    const headStyle = TextStyle(
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontSize: 13,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppColors.primaryDark),
              columnSpacing: 28,
              dataRowMinHeight: 60,
              dataRowMaxHeight: 64,
              dividerThickness: 0.6,
              columns: const [
                DataColumn(label: Text('#', style: headStyle)),
                DataColumn(label: Text('Name', style: headStyle)),
                DataColumn(label: Text('Surname', style: headStyle)),
                DataColumn(label: Text("Father's Name", style: headStyle)),
                DataColumn(label: Text('Contact No', style: headStyle)),
                DataColumn(label: Text('Room', style: headStyle)),
                DataColumn(label: Text('Joined', style: headStyle)),
                DataColumn(label: Text('Actions', style: headStyle)),
              ],
              rows: List.generate(students.length, (index) {
                final s = students[index];
                final room = store.roomById(s.roomId);
                final flagged = store.isFlagged(s);
                final flaggedByMe = store.ownFlagFor(s) != null;

                return DataRow(
                  color: WidgetStatePropertyAll(
                    index.isOdd ? AppColors.zebra : Colors.white,
                  ),
                  cells: [
                    DataCell(Text('${index + 1}')),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.firstName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (flagged) ...[
                            const SizedBox(width: 8),
                            FlagBadge(student: s),
                          ],
                        ],
                      ),
                    ),
                    DataCell(Text(s.surname)),
                    DataCell(Text(s.fatherName)),
                    DataCell(Text(s.contact)),
                    DataCell(
                      room == null
                          ? const StatusBadge(
                              label: 'Not Assigned',
                              color: AppColors.warning,
                            )
                          : StatusBadge(
                              label: 'Room ${room.number}',
                              color: AppColors.primary,
                            ),
                    ),
                    DataCell(Text(formatDate(s.joinDate))),
                    DataCell(
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppColors.textSecondary,
                        ),
                        onSelected: (value) {
                          if (value == 'details') _showDetailsDialog(s);
                          if (value == 'room') _showChangeRoomDialog(s);
                          if (value == 'flag')
                            showFlagStudentDialog(context, s);
                          if (value == 'remove') _confirmRemove(s);
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'details',
                            child: Text('View Details'),
                          ),
                          const PopupMenuItem(
                            value: 'room',
                            child: Text('Change Room'),
                          ),
                          PopupMenuItem(
                            value: 'flag',
                            child: Text(
                              flaggedByMe
                                  ? 'View / Remove Flag'
                                  : 'Flag Student',
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'remove',
                            child: Text('Remove Student'),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
