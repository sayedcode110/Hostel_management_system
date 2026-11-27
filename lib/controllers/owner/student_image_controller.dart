import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class StudentImageController extends GetxController {
  final ImagePicker _picker = ImagePicker();

  final Rx<Uint8List?> selectedImage = Rx<Uint8List?>(null);
  String? fileName;

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70, // compress a bit
    );

    if (image != null) {
      selectedImage.value = await image.readAsBytes(); // works on web + mobile
      fileName = image.name;
    }
  }

  void clearImage() {
    selectedImage.value = null;
    fileName = null;
  }
}
