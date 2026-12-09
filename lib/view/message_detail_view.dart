import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/message_model.dart';
import 'package:vidya_app/controller/message_controller.dart';

class MessageDetailView extends GetView<MessageController> {
  final Datum message;

  const MessageDetailView({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final creator = message.creator;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      appBar: AppBar(
        backgroundColor: const Color(0xFF354494),
        foregroundColor: Colors.white,
        title: const Text("Message"),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.title ?? "",
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "${creator?.firstName ?? ""} ${creator?.lastName ?? ""}",
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                controller.formatDate(message.createdAt),
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),

              const Divider(height: 30),

              Text(
                message.detail ?? "",
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}