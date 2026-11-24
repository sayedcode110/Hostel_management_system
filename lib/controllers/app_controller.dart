import 'package:get/get.dart';
import '../models/application.dart';
import '../services/demo_data.dart';

class AppController extends GetxController {
  final applications = DemoData.applications.toList().obs;
  final search = ''.obs;
  final selectedFilter = 'All'.obs;
  void updateApplication(String id, ApplicationStatus status) {
    final i = applications.indexWhere((e) => e.id == id);
    if (i >= 0) { final old = applications[i]; applications[i] = HostelApplication(id:old.id,applicant:old.applicant,hostel:old.hostel,roomType:old.roomType,submitted:old.submitted,persons:old.persons,status:status); }
  }
  void logout() => Get.offAllNamed('/');
}
