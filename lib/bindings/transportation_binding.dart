import 'package:get/get.dart';
import 'package:vidya_app/controller/transporatation_controller.dart';

class TransportationBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<TransportationController>(TransportationController());
  }
}