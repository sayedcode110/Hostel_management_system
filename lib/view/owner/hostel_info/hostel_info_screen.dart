import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';

class HostelInfoScreen extends StatefulWidget {
  const HostelInfoScreen({super.key});

  @override
  State<HostelInfoScreen> createState() => _HostelInfoScreenState();
}

class _HostelInfoScreenState extends State<HostelInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController(
    text: 'Al Madina Boys Hostel',
  );

  final TextEditingController addressController = TextEditingController(
    text: 'Qasimabad, Hyderabad, Sindh',
  );

  final TextEditingController phoneController = TextEditingController(
    text: '+92 300 1234567',
  );

  final TextEditingController emailController = TextEditingController(
    text: 'info@almadinahostel.com',
  );

  final TextEditingController floorsController = TextEditingController(
    text: '4',
  );

  final TextEditingController roomsController = TextEditingController(
    text: '120',
  );

  final TextEditingController descriptionController = TextEditingController(
    text: 'A comfortable and secure hostel providing quality accommodation for students.',
  );

  bool isEditing = false;

  final List<String> facilities = [
    'Wi-Fi',
    'Mess',
    'Laundry',
    '24/7 Security',
    'Parking',
    'Generator',
    'CCTV Cameras',
    'Study Room',
  ];

  final Set<String> selectedFacilities = {
    'Wi-Fi',
    'Mess',
    'Laundry',
    '24/7 Security',
    'CCTV Cameras',
  };

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    emailController.dispose();
    floorsController.dispose();
    roomsController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void saveInformation() {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hostel information updated successfully'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AppHeader(
            title: 'Hostel Information',
            subtitle: 'View and manage your hostel details',
            userName: 'Owner',
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTopSection(),

                    const SizedBox(height: 25),

                    _buildHostelDetails(),

                    const SizedBox(height: 22),

                    _buildContactDetails(),

                    const SizedBox(height: 22),

                    _buildCapacityDetails(),

                    const SizedBox(height: 22),

                    _buildFacilities(),

                    const SizedBox(height: 22),

                    _buildDescription(),

                    const SizedBox(height: 28),

                    if (isEditing)
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              title: 'Cancel',
                              onPressed: () {
                                setState(() {
                                  isEditing = false;
                                });
                              },
                              height: 48,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: CustomButton(
                              title: 'Save Changes',
                              icon: Icons.save_outlined,
                              onPressed: saveInformation,
                              height: 48,
                            ),
                          ),
                        ],
                      )
                    else
                      CustomButton(
                        title: 'Edit Hostel Information',
                        icon: Icons.edit_outlined,
                        onPressed: () {
                          setState(() {
                            isEditing = true;
                          });
                        },
                        height: 50,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white24,
            child: Icon(Icons.apartment, color: Colors.white, size: 36),
          ),
          SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hostel Profile',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Manage your hostel profile and facilities',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }

  Widget _buildHostelDetails() {
    return _buildSection(
      title: 'Basic Information',
      icon: Icons.apartment_outlined,
      child: Column(
        children: [
          _field('Hostel Name', nameController, Icons.business_outlined),
          const SizedBox(height: 16),
          _field(
            'Hostel Address',
            addressController,
            Icons.location_on_outlined,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildContactDetails() {
    return _buildSection(
      title: 'Contact Information',
      icon: Icons.contact_phone_outlined,
      child: Column(
        children: [
          _field('Phone Number', phoneController, Icons.phone_outlined),
          const SizedBox(height: 16),
          _field('Email Address', emailController, Icons.email_outlined),
        ],
      ),
    );
  }

  Widget _buildCapacityDetails() {
    return _buildSection(
      title: 'Hostel Capacity',
      icon: Icons.meeting_room_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 500;

          final floors = _field(
            'Total Floors',
            floorsController,
            Icons.layers_outlined,
            keyboardType: TextInputType.number,
          );

          final rooms = _field(
            'Total Rooms',
            roomsController,
            Icons.door_front_door_outlined,
            keyboardType: TextInputType.number,
          );

          if (!isWide) {
            return Column(
              children: [floors, const SizedBox(height: 16), rooms],
            );
          }

          return Row(
            children: [
              Expanded(child: floors),
              const SizedBox(width: 18),
              Expanded(child: rooms),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFacilities() {
    return _buildSection(
      title: 'Hostel Facilities',
      icon: Icons.home_work_outlined,
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: facilities.map((facility) {
          final selected = selectedFacilities.contains(facility);

          return FilterChip(
            label: Text(facility),
            selected: selected,
            showCheckmark: true,
            onSelected: isEditing
                ? (value) {
                    setState(() {
                      if (value) {
                        selectedFacilities.add(facility);
                      } else {
                        selectedFacilities.remove(facility);
                      }
                    });
                  }
                : null,
            selectedColor: AppColors.primary.withValues(alpha: 0.12),
            checkmarkColor: AppColors.primary,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDescription() {
    return _buildSection(
      title: 'Hostel Description',
      icon: Icons.description_outlined,
      child: _field(
        'Description',
        descriptionController,
        Icons.edit_note_outlined,
        maxLines: 4,
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return CustomTextField(
      label: label,
      hint: 'Enter $label',
      controller: controller,
      prefixIcon: icon,
      maxLines: maxLines,
      keyboardType: keyboardType,
      enabled: isEditing,
    );
  }
}
