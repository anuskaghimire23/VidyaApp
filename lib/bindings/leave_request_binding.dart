import 'package:get/get.dart';
import 'package:vidya_app/controller/leave_req-controller.dart';

class LeaveRequestBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LeaveRequestController>(LeaveRequestController());
  }
}