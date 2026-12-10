import 'package:get/get.dart';
import 'package:vidya_app/controller/attendance_controller.dart';

class AttendanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AttendanceController>(AttendanceController());
  }
}