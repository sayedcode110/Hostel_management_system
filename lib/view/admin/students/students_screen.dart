import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../models/student_model.dart';
import '../layout/admin_layout.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final HostelStore store = HostelStore.instance;
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  bool isSaving = false;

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
          selectedIndex: 1,
          title: 'Students',
          subtitle: 'Manage registered hostel students',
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
      return _errorView();
    }

    final query = searchQuery.trim().toLowerCase();

    final filteredStudents = store.students.where((student) {
      final room = store.roomById(student.roomId);
      final roomNumber = room?.number.toLowerCase() ?? '';

      return student.fullName.toLowerCase().contains(query) ||
          student.contact.toLowerCase().contains(query) ||
          student.cnic.toLowerCase().contains(query) ||
          roomNumber.contains(query);
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading(),
          const SizedBox(height: 22),
          _buildSummary(),
          const SizedBox(height: 22),
          _buildSearch(),
          const SizedBox(height: 20),
          _buildStudentsTable(filteredStudents),
          const SizedBox(height: 14),
          Text(
            'Showing ${filteredStudents.length} of ${store.students.length} students',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 42),
            const SizedBox(height: 12),
            const Text('Unable to load students'),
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

  Widget _buildHeading() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 550;

        final heading = const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'All Students',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'View and manage students in your hostel',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        );

        final button = ElevatedButton.icon(
          onPressed: isSaving ? null : _showAddStudentDialog,
          icon: const Icon(Icons.add),
          label: const Text('Add Student'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 14), button],
          );
        }

        return Row(
          children: [
            Expanded(child: heading),
            button,
          ],
        );
      },
    );
  }

  Widget _buildSummary() {
    final total = store.students.length;
    final assigned = store.students.where((s) => s.roomId != null).length;
    final unassigned = store.unassignedStudents.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 850
            ? 3
            : constraints.maxWidth >= 500
            ? 2
            : 1;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: columns == 1 ? 4 : 1.8,
          children: [
            _summaryCard(
              'Total Students',
              '$total',
              Icons.people_outline,
              AppColors.primary,
            ),
            _summaryCard(
              'Assigned Students',
              '$assigned',
              Icons.meeting_room_outlined,
              AppColors.success,
            ),
            _summaryCard(
              'Unassigned',
              '$unassigned',
              Icons.person_search_outlined,
              AppColors.warning,
            ),
          ],
        );
      },
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 24),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (value) {
          setState(() => searchQuery = value);
        },
        decoration: InputDecoration(
          hintText: 'Search by name, phone, CNIC or room...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: searchQuery.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    searchController.clear();
                    setState(() => searchQuery = '');
                  },
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: AppColors.background,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildStudentsTable(List<Student> students) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: students.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(35),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 38,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No students found',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 28,
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                columns: const [
                  DataColumn(label: Text('Student')),
                  DataColumn(label: Text('Phone')),
                  DataColumn(label: Text('CNIC')),
                  DataColumn(label: Text('Room')),
                  DataColumn(label: Text('Join Date')),
                  DataColumn(label: Text('Action')),
                ],
                rows: students.map((student) {
                  final room = store.roomById(student.roomId);

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          student.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(
                        Text(
                          student.contact.isEmpty
                              ? 'Not provided'
                              : student.contact,
                        ),
                      ),
                      DataCell(
                        Text(
                          student.cnic.isEmpty ? 'Not provided' : student.cnic,
                        ),
                      ),
                      DataCell(Text(room?.number ?? 'Unassigned')),
                      DataCell(Text(_formatDate(student.joinDate))),
                      DataCell(
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                _showStudentDetails(student);
                              },
                              icon: const Icon(
                                Icons.visibility_outlined,
                                color: AppColors.primary,
                              ),
                              tooltip: 'View details',
                            ),
                            IconButton(
                              onPressed: () {
                                _showAssignRoomDialog(student);
                              },
                              icon: const Icon(
                                Icons.meeting_room_outlined,
                                color: AppColors.secondary,
                              ),
                              tooltip: 'Assign room',
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  // ---------- Add Student ----------

  Future<void> _showAddStudentDialog() async {
    final formKey = GlobalKey<FormState>();

    final firstNameController = TextEditingController();
    final surnameController = TextEditingController();
    final fatherController = TextEditingController();
    final phoneController = TextEditingController();
    final cnicController = TextEditingController();
    final addressController = TextEditingController();

    String? selectedRoomId;
    bool saving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Register New Student'),
              content: SizedBox(
                width: MediaQuery.of(context).size.width > 700
                    ? 600
                    : MediaQuery.of(context).size.width * 0.85,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _formField(
                          controller: firstNameController,
                          label: 'First Name',
                          icon: Icons.person_outline,
                          requiredField: true,
                        ),
                        const SizedBox(height: 12),
                        _formField(
                          controller: surnameController,
                          label: 'Surname',
                          icon: Icons.person_outline,
                          requiredField: true,
                        ),
                        const SizedBox(height: 12),
                        _formField(
                          controller: fatherController,
                          label: 'Father Name',
                          icon: Icons.person_outline,
                          requiredField: true,
                        ),
                        const SizedBox(height: 12),
                        _formField(
                          controller: phoneController,
                          label: 'Contact Number',
                          icon: Icons.phone_outlined,
                          requiredField: true,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 12),
                        _formField(
                          controller: cnicController,
                          label: 'CNIC (optional)',
                          icon: Icons.badge_outlined,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        _formField(
                          controller: addressController,
                          label: 'Address (optional)',
                          icon: Icons.location_on_outlined,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          initialValue: selectedRoomId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Assign Room (optional)',
                            prefixIcon: Icon(Icons.meeting_room_outlined),
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('No room assigned'),
                            ),
                            ...store.rooms
                                .where((room) => store.freeBeds(room) > 0)
                                .map(
                                  (room) => DropdownMenuItem<String?>(
                                    value: room.id,
                                    child: Text(
                                      'Room ${room.number} '
                                      '(${store.freeBeds(room)} beds available)',
                                    ),
                                  ),
                                ),
                          ],
                          onChanged: saving
                              ? null
                              : (value) {
                                  setDialogState(() {
                                    selectedRoomId = value;
                                  });
                                },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() => saving = true);

                          try {
                            final success = await store.addStudent(
                              firstName: firstNameController.text.trim(),
                              surname: surnameController.text.trim(),
                              fatherName: fatherController.text.trim(),
                              contact: phoneController.text.trim(),
                              cnic: cnicController.text.trim(),
                              address: addressController.text.trim(),
                              roomId: selectedRoomId,
                            );

                            if (!dialogContext.mounted) return;

                            if (success) {
                              Navigator.pop(dialogContext);
                              _showMessage('Student registered successfully');
                            } else {
                              setDialogState(() => saving = false);
                              _showMessage(
                                'Could not register student. Check room availability.',
                                isError: true,
                              );
                            }
                          } catch (e) {
                            if (!dialogContext.mounted) return;
                            setDialogState(() => saving = false);
                            _showMessage('Error: $e', isError: true);
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Register Student'),
                ),
              ],
            );
          },
        );
      },
    );

    firstNameController.dispose();
    surnameController.dispose();
    fatherController.dispose();
    phoneController.dispose();
    cnicController.dispose();
    addressController.dispose();
  }

  Widget _formField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool requiredField = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      validator: requiredField
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return 'This field is required';
              }
              return null;
            }
          : null,
    );
  }

  // ---------- Assign Room ----------

  Future<void> _showAssignRoomDialog(Student student) async {
    String? selectedRoomId = student.roomId;

    final availableRooms = store.rooms.where((room) {
      return store.freeBeds(room) > 0 || room.id == student.roomId;
    }).toList();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Assign Room: ${student.fullName}'),
              content: DropdownButtonFormField<String?>(
                initialValue: selectedRoomId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Select Room',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Unassigned'),
                  ),
                  ...availableRooms.map(
                    (room) => DropdownMenuItem<String?>(
                      value: room.id,
                      child: Text(
                        'Room ${room.number} '
                        '(${store.freeBeds(room)} available)',
                      ),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setDialogState(() => selectedRoomId = value);
                },
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      final success = await store.assignRoom(
                        student.id,
                        selectedRoomId,
                      );

                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext);

                      _showMessage(
                        success
                            ? 'Room assignment updated'
                            : 'Could not assign this room',
                        isError: !success,
                      );
                    } catch (e) {
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);
                      _showMessage('Error: $e', isError: true);
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ---------- Student Details ----------

  void _showStudentDetails(Student student) {
    final room = store.roomById(student.roomId);

    showDialog(
      context: context,
      builder: (dialogContext) {
        final screenWidth = MediaQuery.of(dialogContext).size.width;
        final dialogWidth = screenWidth > 900 ? 760.0 : screenWidth * 0.9;

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: SizedBox(
            width: dialogWidth,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Student Details',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _detailRow('Student Name', student.fullName),
                          _detailRow('Father Name', student.fatherName),
                          _detailRow('Contact Number', student.contact),
                          _detailRow('CNIC', student.cnic),
                          _detailRow('Address', student.address),
                          _detailRow(
                            'Room Number',
                            room?.number ?? 'Unassigned',
                          ),
                          _detailRow(
                            'Join Date',
                            _formatDate(student.joinDate),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    final displayValue = value.trim().isEmpty ? 'Not provided' : value.trim();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 5),
          SelectableText(
            displayValue,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
      ),
    );
  }
}
