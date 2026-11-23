import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hostels_management_system/controllers/auth_controller.dart';

class AddHostelScreen extends StatefulWidget {
  const AddHostelScreen({super.key});

  @override
  State<AddHostelScreen> createState() => _AddHostelScreenState();
}

class _AddHostelScreenState extends State<AddHostelScreen> {
  final _formKey = GlobalKey<FormState>();

  final hostelNameController = TextEditingController();
  final hostelAddressController = TextEditingController();
  final ownerNameController = TextEditingController();
  final ownerEmailController = TextEditingController();
  final ownerPasswordController = TextEditingController();

  bool isloading = false;

  @override
  void dispose() {
    hostelNameController.dispose();
    hostelAddressController.dispose();
    ownerEmailController.dispose();
    ownerNameController.dispose();
    ownerPasswordController.dispose();
    super.dispose();
  }

  Future<void> saveHostel() async {
    setState(() => isloading = true);
    try {
      final authController = Get.find<AuthController>();

      // 1. Pehle Owner ka account banaya,
      String ownerId = await authController.createOwnerAccount(
        ownerNameController.text.trim(),
        ownerEmailController.text.trim(),
        ownerPasswordController.text.trim(),
      );

      // 2. Ab Hostel ka data save kiya,
      await FirebaseFirestore.instance.collection('hostels').add({
        'hostelName': hostelNameController.text.trim(),
        'address': hostelAddressController.text.trim(),
        'ownerId': ownerId,
        'ownerName': ownerNameController.text.trim(),
        'ownerEmail': ownerEmailController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      await authController.logout();

      Get.snackbar('Success', 'Hostel aur Owner account ban gaya!');

      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', e.toString());
      setState(() => isloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Hostel & Owner')),
      body: isloading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text(
                      'Hostel Details',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: hostelNameController,
                      decoration: const InputDecoration(
                        labelText: 'Hostel Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: hostelAddressController,
                      decoration: const InputDecoration(
                        labelText: 'Hostel Address',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 25),

                    const Text(
                      'Owner Details (Login Account)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: ownerNameController,
                      decoration: const InputDecoration(
                        labelText: 'Owner Name',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: ownerEmailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Owner Email',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: ownerPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Owner Password (Min 6 chars)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value!.length < 6 ? 'Min 6 chars required' : null,
                    ),
                    const SizedBox(height: 25),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            saveHostel();
                          }
                        },
                        child: const Text('Save Hostel & Create Owner'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
