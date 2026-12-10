import 'package:get/get.dart';
import 'package:vidya_app/controller/academics_controller.dart';

class AcademicsBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AcademicsController>(AcademicsController());
  }
}