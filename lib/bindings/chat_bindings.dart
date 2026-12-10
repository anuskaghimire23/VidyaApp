import 'package:dio/dio.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/chat_contoller.dart';
import 'package:vidya_app/service/chat_service.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ChatController>(
      ChatController(
        service: ChatService(dio: Dio()),
      ),
    );
  }
}