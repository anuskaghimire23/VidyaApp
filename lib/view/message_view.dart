import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/message_controller.dart';
import 'package:vidya_app/view/chat_view.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class MessageView extends GetView<MessageController> {
const MessageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: const Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: const Text("Message "),
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Get.offAllNamed('/dashboard');
          },
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),
      body: const ChatView(),
      bottomNavigationBar: BottomNavBar(currentIndex: 1),
    );
  }
}
