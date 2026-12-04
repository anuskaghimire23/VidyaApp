import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class MessageView extends StatelessWidget {
  const MessageView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: const Text("Messages"),
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Get.offAllNamed('/dashboard');
          },
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),
      body: const Center(child: Text('Welcome to the Messages!')),
    );
  }
}
