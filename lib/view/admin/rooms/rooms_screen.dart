import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../layout/admin_layout.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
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
          selectedIndex: 2,
          title: 'Rooms Management',
          subtitle: 'Manage hostel rooms and availability',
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
              const Icon(Icons.error_outline, color: Colors.red, size: 40),
              const SizedBox(height: 12),
              const Text('Unable to load rooms'),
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

    final rooms = store.rooms.where((room) {
      final number = room.number.toString().toLowerCase();
      final floor = room.floor.toString().toLowerCase();
      final query = searchQuery.trim().toLowerCase();

      final matchesSearch = number.contains(query) || floor.contains(query);

      final freeBeds = store.freeBeds(room);
      final status = freeBeds > 0 ? 'Available' : 'Occupied';

      final matchesStatus = selectedStatus == 'All' || status == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeading(),
          const SizedBox(height: 22),
          _buildOverview(),
          const SizedBox(height: 28),
          const Text(
            'All Rooms',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSearchAndFilters(),
          const SizedBox(height: 20),
          _buildRoomsTable(rooms),
          const SizedBox(height: 14),
          Text(
            'Showing ${rooms.length} of ${store.rooms.length} rooms',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeading() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 500;

        final heading = const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Room Overview',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'View room capacity, rent and availability',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ],
        );

        final addButton = ElevatedButton.icon(
          onPressed: () => _showAddRoomDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Add Room'),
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
            children: [heading, const SizedBox(height: 14), addButton],
          );
        }

        return Row(
          children: [
            Expanded(child: heading),
            addButton,
          ],
        );
      },
    );
  }

  Widget _buildOverview() {
    final totalRooms = store.rooms.length;
    final availableRooms = store.rooms
        .where((room) => store.freeBeds(room) > 0)
        .length;
    final occupiedRooms = totalRooms - availableRooms;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 550
            ? 2
            : 1;

        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: columns == 1 ? 4 : 1.8,
          children: [
            _overviewCard(
              'Total Rooms',
              '$totalRooms',
              Icons.meeting_room_outlined,
              AppColors.primary,
            ),
            _overviewCard(
              'Available Rooms',
              '$availableRooms',
              Icons.check_circle_outline,
              AppColors.success,
            ),
            _overviewCard(
              'Fully Occupied',
              '$occupiedRooms',
              Icons.people_outline,
              AppColors.secondary,
            ),
            _overviewCard(
              'Total Beds',
              '${store.totalBeds}',
              Icons.bed_outlined,
              AppColors.warning,
            ),
          ],
        );
      },
    );
  }

  Widget _overviewCard(String title, String value, IconData icon, Color color) {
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
          Icon(icon, color: color, size: 25),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search by room number or floor...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        searchController.clear();
                        setState(() {
                          searchQuery = '';
                        });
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
          const SizedBox(height: 16),
          const Text(
            'Filter by availability',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _statusFilter('All'),
              _statusFilter('Available'),
              _statusFilter('Occupied'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusFilter(String status) {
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
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildRoomsTable(List<dynamic> rooms) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: rooms.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(35),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.meeting_room_outlined,
                      size: 38,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'No rooms found',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 30,
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                columns: const [
                  DataColumn(label: Text('Room No.')),
                  DataColumn(label: Text('Floor')),
                  DataColumn(label: Text('Capacity')),
                  DataColumn(label: Text('Occupied')),
                  DataColumn(label: Text('Available Beds')),
                  DataColumn(label: Text('Rent / Bed')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Action')),
                ],
                rows: rooms.map((room) {
                  final occupied = store.occupantsOf(room.id).length;
                  final freeBeds = store.freeBeds(room);
                  final status = freeBeds > 0 ? 'Available' : 'Occupied';

                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          room.number.toString(),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      DataCell(Text(room.floor.toString())),
                      DataCell(Text('${room.capacity}')),
                      DataCell(Text('$occupied')),
                      DataCell(Text('$freeBeds')),
                      DataCell(Text(formatRs(room.rentPerBed))),
                      DataCell(_statusBadge(status)),
                      DataCell(
                        IconButton(
                          onPressed: () {
                            _showRoomDetails(context, room);
                          },
                          icon: const Icon(
                            Icons.visibility_outlined,
                            color: AppColors.primary,
                          ),
                          tooltip: 'View details',
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
    );
  }

  Widget _statusBadge(String status) {
    final color = status == 'Available'
        ? AppColors.success
        : AppColors.secondary;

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

  void _showRoomDetails(BuildContext context, dynamic room) {
    final occupied = store.occupantsOf(room.id).length;
    final freeBeds = store.freeBeds(room);
    final status = freeBeds > 0 ? 'Available' : 'Occupied';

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
                  Text(
                    'Room ${room.number}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _detailRow('Room Number', room.number.toString()),
                  _detailRow('Floor', room.floor.toString()),
                  _detailRow('Total Capacity', '${room.capacity}'),
                  _detailRow('Occupied Beds', '$occupied'),
                  _detailRow('Available Beds', '$freeBeds'),
                  _detailRow('Rent Per Bed', formatRs(room.rentPerBed)),
                  _detailRow('Availability', status),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddRoomDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final numberController = TextEditingController();
    final floorController = TextEditingController();
    final capacityController = TextEditingController();
    final rentController = TextEditingController();

    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Room'),
              content: SizedBox(
                width: MediaQuery.of(context).size.width > 700
                    ? 600
                    : MediaQuery.of(context).size.width * 0.25,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: numberController,
                          decoration: const InputDecoration(
                            labelText: 'Room Number',
                            prefixIcon: Icon(Icons.meeting_room_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter room number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: floorController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Floor',
                            hintText: '0 for Ground Floor',
                            prefixIcon: Icon(Icons.layers_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final floor = int.tryParse(value ?? '');
                            if (floor == null || floor < 0) {
                              return 'Enter a valid floor (0 or above)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: capacityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Total Bed Capacity',
                            prefixIcon: Icon(Icons.bed_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final capacity = int.tryParse(value ?? '');
                            if (capacity == null || capacity <= 0) {
                              return 'Capacity must be at least 1';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: rentController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Rent Per Bed (Rs.)',
                            prefixIcon: Icon(Icons.currency_exchange),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final rent = int.tryParse(value ?? '');
                            if (rent == null || rent <= 0) {
                              return 'Enter a valid rent amount';
                            }
                            return null;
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
                ElevatedButton.icon(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() => saving = true);

                          try {
                            final success = await store.addRoom(
                              number: numberController.text.trim(),
                              floor: int.parse(floorController.text.trim()),
                              capacity: int.parse(
                                capacityController.text.trim(),
                              ),
                              rentPerBed: int.parse(rentController.text.trim()),
                            );

                            if (!dialogContext.mounted) return;

                            if (success) {
                              Navigator.pop(dialogContext);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Room added successfully'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            } else {
                              setDialogState(() => saving = false);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Room already exists or hostel is unavailable',
                                  ),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() => saving = false);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error adding room: $e'),
                                backgroundColor: AppColors.error,
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.add),
                  label: saving
                      ? const Text('Saving...')
                      : const Text('Add Room'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      numberController.dispose();
      floorController.dispose();
      capacityController.dispose();
      rentController.dispose();
    });
  }
}
