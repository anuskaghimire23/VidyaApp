import 'package:get/get.dart';
import 'package:vidya_app/controller/assignment_controller.dart';

class AssignmentBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AssignmentController>(AssignmentController());
  }
}