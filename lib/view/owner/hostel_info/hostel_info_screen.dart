import 'package:flutter/material.dart';

import '../../../controllers/owner/hostel_store.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/hero_banner.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_textfield.dart';

class HostelInfoScreen extends StatefulWidget {
  const HostelInfoScreen({super.key});

  @override
  State<HostelInfoScreen> createState() => _HostelInfoScreenState();
}

class _HostelInfoScreenState extends State<HostelInfoScreen> {
  final HostelStore store = HostelStore.instance;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController addressController;
  late TextEditingController phoneController;
  late TextEditingController descriptionController;

  bool isEditing = false;
  bool isSaving = false;

  final List<String> availableFacilities = [
    'Wi-Fi',
    'Mess',
    'Laundry',
    '24/7 Security',
    'Parking',
    'Generator',
    'CCTV Cameras',
    'Study Room',
  ];

  final Set<String> selectedFacilities = {};

  @override
  void initState() {
    super.initState();
    // Initialize controllers with real data from Store
    nameController = TextEditingController(text: store.hostelName);
    addressController = TextEditingController(text: store.hostelAddress);
    phoneController = TextEditingController(text: store.hostelPhone);
    descriptionController = TextEditingController(
      text: store.hostelDescription,
    );
    selectedFacilities.addAll(store.hostelFacilities);
  }

  @override
  void dispose() {
    nameController.dispose();
    addressController.dispose();
    phoneController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> saveInformation() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      await store.updateHostelInfo(
        name: nameController.text.trim(),
        address: addressController.text.trim(),
        phone: phoneController.text.trim(),
        description: descriptionController.text.trim(),
        facilities: selectedFacilities.toList(),
      );

      if (!mounted) return;
      setState(() {
        isEditing = false;
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hostel info updated in database!'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error updating: $e')));
    }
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

          return Column(
            children: [
              AppHeader(
                title: 'Hostel Information',
                subtitle: 'View and manage your hostel details',
                userName: store.ownerName,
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
                        _buildFacilities(),
                        const SizedBox(height: 22),
                        _buildDescription(),
                        const SizedBox(height: 28),

                        if (isSaving)
                          const Center(child: CircularProgressIndicator())
                        else if (isEditing)
                          Row(
                            children: [
                              Expanded(
                                child: CustomButton(
                                  title: 'Cancel',
                                  onPressed: () {
                                    setState(() => isEditing = false);
                                    // Reset to store values
                                    nameController.text = store.hostelName;
                                    addressController.text =
                                        store.hostelAddress;
                                    phoneController.text = store.hostelPhone;
                                    descriptionController.text =
                                        store.hostelDescription;
                                    selectedFacilities.clear();
                                    selectedFacilities.addAll(
                                      store.hostelFacilities,
                                    );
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
                            onPressed: () => setState(() => isEditing = true),
                            height: 50,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopSection() {
    return HeroBanner(
      eyebrow: 'Hostel profile',
      title: store.hostelName.isNotEmpty ? store.hostelName : 'Hostel Profile',
      subtitle: 'Manage your hostel profile and facilities',
      stats: [HeroStat('${store.hostelFacilities.length}', 'Facilities')],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppDecor.card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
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
          // Read-only Owner Email (not editable here)
          IgnorePointer(
            child: _field(
              'Owner Email',
              TextEditingController(text: store.ownerEmail),
              Icons.email_outlined,
            ),
          ),
        ],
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
        children: availableFacilities.map((facility) {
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
            backgroundColor: AppColors.background,
            selectedColor: AppColors.primary.withValues(alpha: 0.12),
            checkmarkColor: AppColors.primary,
            labelStyle: TextStyle(
              color: selected ? AppColors.primary : AppColors.textPrimary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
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
