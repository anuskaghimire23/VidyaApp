import 'package:dio/dio.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/message_controller.dart';
import 'package:vidya_app/service/message_service.dart';

class MessageBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<MessageController>(
      MessageController(
        service: MessageService(dio: Dio()),
      ),
    );
  }
}