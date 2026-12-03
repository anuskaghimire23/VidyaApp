
import 'package:get/get.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/controller/dashboard_controller.dart';
import 'package:vidya_app/controller/leave_req-controller.dart';

class ControllerBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<DashboardController>(DashboardController(), permanent: true);
    Get.put<LeaveRequestController>(LeaveRequestController(), permanent: true);
  }
}
