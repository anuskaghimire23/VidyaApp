
import 'package:get/get.dart';
import 'package:dio/dio.dart';

import 'package:vidya_app/controller/appointment_controller.dart';
import 'package:vidya_app/service/appointment_service.dart';

class AppointmentBinding extends Bindings {
  @override
  void dependencies() {

    // Register Appointment Service
    Get.put<AppointmentService>(
      AppointmentService(
        dio: Get.find<Dio>(),
      ),
    );

    // Register Appointment Controller
    Get.put<AppointmentController>(
      AppointmentController(
        service: Get.find<AppointmentService>(),
      ),
    );
  }
}
