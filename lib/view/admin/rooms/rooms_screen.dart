import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';

class RoomsScreen extends StatefulWidget {
  const RoomsScreen({super.key});

  @override
  State<RoomsScreen> createState() => _RoomsScreenState();
}

class _RoomsScreenState extends State<RoomsScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';
  String selectedStatus = 'All';

  final List<Map<String, dynamic>> rooms = [
    {
      'number': 'A-101',
      'type': 'Single',
      'capacity': '1 Person',
      'price': 'Rs. 12,000',
      'status': 'Available',
    },
    {
      'number': 'A-102',
      'type': 'Double',
      'capacity': '2 Persons',
      'price': 'Rs. 18,000',
      'status': 'Occupied',
    },
    {
      'number': 'B-201',
      'type': 'Triple',
      'capacity': '3 Persons',
      'price': 'Rs. 24,000',
      'status': 'Occupied',
    },
    {
      'number': 'B-202',
      'type': 'Single',
      'capacity': '1 Person',
      'price': 'Rs. 12,000',
      'status': 'Maintenance',
    },
    {
      'number': 'C-301',
      'type': 'Double',
      'capacity': '2 Persons',
      'price': 'Rs. 18,000',
      'status': 'Available',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredRooms = rooms.where((room) {
      final matchesSearch = room['number'].toString().toLowerCase().contains(
        searchQuery.toLowerCase(),
      );

      final matchesStatus =
          selectedStatus == 'All' || room['status'] == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Rooms Management',
            subtitle: 'Manage hostel rooms and availability',
            userName: 'Admin',
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Room Overview',
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _showAddRoomDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Room'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth > 800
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
                          _overviewCard(
                            'Total Rooms',
                            rooms.length.toString(),
                            Icons.meeting_room_outlined,
                            AppColors.primary,
                          ),
                          _overviewCard(
                            'Available',
                            rooms
                                .where((r) => r['status'] == 'Available')
                                .length
                                .toString(),
                            Icons.check_circle_outline,
                            AppColors.success,
                          ),
                          _overviewCard(
                            'Occupied',
                            rooms
                                .where((r) => r['status'] == 'Occupied')
                                .length
                                .toString(),
                            Icons.people_outline,
                            AppColors.secondary,
                          ),
                          _overviewCard(
                            'Maintenance',
                            rooms
                                .where((r) => r['status'] == 'Maintenance')
                                .length
                                .toString(),
                            Icons.build_outlined,
                            AppColors.warning,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'All Rooms',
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
                            hintText: 'Search by room number...',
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
                              _statusFilter('All'),
                              _statusFilter('Available'),
                              _statusFilter('Occupied'),
                              _statusFilter('Maintenance'),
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
                    child: filteredRooms.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(30),
                            child: Center(child: Text('No rooms found')),
                          )
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columnSpacing: 35,
                              columns: const [
                                DataColumn(label: Text('Room No.')),
                                DataColumn(label: Text('Room Type')),
                                DataColumn(label: Text('Capacity')),
                                DataColumn(label: Text('Monthly Price')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Action')),
                              ],
                              rows: filteredRooms.map((room) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        room['number'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DataCell(Text(room['type'])),
                                    DataCell(Text(room['capacity'])),
                                    DataCell(Text(room['price'])),
                                    DataCell(_statusBadge(room['status'])),
                                    DataCell(
                                      IconButton(
                                        onPressed: () {
                                          _showRoomDetails(context, room);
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
                ],
              ),
            ),
          ),
        ],
      ),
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
          Icon(icon, color: color, size: 27),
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
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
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

  Widget _statusBadge(String status) {
    Color color;

    switch (status) {
      case 'Available':
        color = AppColors.success;
        break;
      case 'Occupied':
        color = AppColors.secondary;
        break;
      default:
        color = AppColors.warning;
    }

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

  void _showRoomDetails(BuildContext context, Map<String, dynamic> room) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Room ${room['number']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Type: ${room['type']}'),
              const SizedBox(height: 10),
              Text('Capacity: ${room['capacity']}'),
              const SizedBox(height: 10),
              Text('Monthly Price: ${room['price']}'),
              const SizedBox(height: 10),
              Text('Status: ${room['status']}'),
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

  void _showAddRoomDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Room'),
          content: const Text('Room creation form will be added here.'),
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
