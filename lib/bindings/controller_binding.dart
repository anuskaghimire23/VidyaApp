
import 'package:get/get.dart';
import 'package:dio/dio.dart';

import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class ControllerBindings extends Bindings {
  @override
  void dependencies() {

    // Register existing Dio connection
    Get.put<Dio>(
      DioConnection.dio,
      permanent: true,
    );

    // Register Auth Controller
    Get.put<AuthController>(
      AuthController(),
      permanent: true,
    );
  }
}
