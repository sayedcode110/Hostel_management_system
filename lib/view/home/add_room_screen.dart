import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddRoomScreen extends StatefulWidget {
  final String hostelId;
  const AddRoomScreen({super.key, required this.hostelId});

  @override
  State<AddRoomScreen> createState() => _AddRoomScreenState();
}

class _AddRoomScreenState extends State<AddRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final roomNumberController = TextEditingController();
  final floorController = TextEditingController();
  final roomTypeController = TextEditingController();
  final totalBedsController = TextEditingController();
  final monthlyRentController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    roomNumberController.dispose();
    floorController.dispose();
    roomTypeController.dispose();
    totalBedsController.dispose();
    monthlyRentController.dispose();
    super.dispose();
  }

  // Ye function database mein data save karega
  Future<void> saveRoom() async {
    setState(() => isLoading = true);
    try {
      await FirebaseFirestore.instance.collection('rooms').add({
        'hostelId': widget.hostelId,
        'roomNumber': roomNumberController.text.trim(),
        'floor': floorController.text.trim(),
        'roomType': roomTypeController.text.trim(),
        'totalBeds': int.parse(totalBedsController.text.trim()),
        'monthlyRent': double.parse(monthlyRentController.text.trim()),
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      Get.snackbar(
        'Success',
        'Room added successfully!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed('/owner_home');

      Get.back();
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text(
          'Add New Room',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Room Details',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: roomNumberController,
                              decoration: InputDecoration(
                                labelText: 'Room Number',
                                hintText: 'e.g. 101',
                                prefixIcon: const Icon(
                                  Icons.door_front_door_outlined,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              controller: floorController,
                              decoration: InputDecoration(
                                labelText: 'Floor',
                                hintText: 'e.g. 1st Floor',
                                prefixIcon: const Icon(Icons.stairs_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 15),
                            TextFormField(
                              controller: roomTypeController,
                              decoration: InputDecoration(
                                labelText: 'Room Type',
                                hintText: 'e.g. Single, Sharing',
                                prefixIcon: const Icon(Icons.bed_outlined),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (value) =>
                                  value!.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: totalBedsController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Total Beds',
                                      prefixIcon: const Icon(Icons.numbers),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    validator: (value) =>
                                        value!.isEmpty ? 'Required' : null,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: TextFormField(
                                    controller: monthlyRentController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: 'Monthly Rent',
                                      prefixIcon: const Icon(
                                        Icons.attach_money,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    validator: (value) =>
                                        value!.isEmpty ? 'Required' : null,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                            SizedBox(
                              height: 50,
                              child: ElevatedButton(
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    saveRoom();
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text(
                                  'Save Room',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
