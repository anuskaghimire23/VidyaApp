import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/message_controller.dart';
import 'package:vidya_app/view/chat_view.dart';

import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class MessageView extends GetView<MessageController> {
  const MessageView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F8F8),

        appBar: AppBar(
          backgroundColor: const Color(0xFF354494),
          foregroundColor: Colors.white,
          centerTitle: true,
          automaticallyImplyLeading: false,
          title: const Text("Messages", style: TextStyle(fontSize: 18)),
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: "Announcements"),
              Tab(text: "Chats"),
            ],
          ),
        ),

        body: 
        const TabBarView(children: [AnnouncementTab(), ChatView()]),

        bottomNavigationBar: BottomNavBar(currentIndex: 1),
      ),
    );
  }
}

// Existing announcements
class AnnouncementTab extends GetView<MessageController> {
  const AnnouncementTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.messages.isEmpty) {
        return const Center(
          child: Text("No Messages Yet", style: TextStyle(color: Colors.grey)),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.getMessages,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          itemCount: controller.messages.length,
          itemBuilder: (context, index) {
            final message = controller.messages[index];

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, bottom: 12),
                  child: Text(
                    controller.formatDate(message.createdAt),
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                ),

                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () {
                      controller.openMessage(message);
                    },
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.82,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFEFF4),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if ((message.title ?? "").isNotEmpty) ...[
                            Text(
                              message.title!,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                          ],
                          Text(
                            message.detail ?? "",
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              controller.formatTime(message.createdAt),
                              style: const TextStyle(
                                fontSize: 9,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    });
  }
}
