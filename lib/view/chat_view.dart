import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/message_controller.dart';
import 'package:vidya_app/view/individual_chat_view.dart';

class ChatView extends GetView<MessageController> {
  const ChatView({super.key});
  static const Color primaryColor = Color(0xFF35419B);
  String? resolvePhotoUrl(String? photo) {
    if (photo == null) return null;
    final trimmed = photo.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
      return null; 
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final path = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;

    return 'https://stggems.vidyapp.com/$path';
  }

  Widget buildAvatar(String? photo, String? name, {double size = 48}) {
    final photoUrl = resolvePhotoUrl(photo);

    final initial = (name?.trim().isNotEmpty == true)
        ? name!.trim()[0].toUpperCase()
        : 'U';

    return CircleAvatar(
      radius: size / 2,
      backgroundColor: primaryColor.withValues(alpha: 0.10),
      child: photoUrl == null 
          ? Text(
              initial,
              style: const TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            )
          : ClipOval(
              child: Image.network(
                photoUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Text(
                  initial,
                  style: const TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.conversations.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
 
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        body: RefreshIndicator(
          onRefresh: controller.loadChat,
          child: controller.conversations.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SizedBox(height: 120),
                    _emptySection(
                      icon: Icons.chat_bubble_outline,
                      title: 'No conversations yet',
                      subtitle:
                          'Tap the message button to start a conversation.',
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 90),
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Chats',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${controller.conversations.length}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    ...controller.conversations.map((item) {
                      final displayName =
                          item.other?.name?.trim().isNotEmpty == true
                          ? item.other!.name!.trim()
                          : 'Chat';

                      final lastMessage = item.lastMessage?.trim() ?? '';

                      final unread = item.unreadCount ?? 0;

                      final subtitle = lastMessage.isEmpty
                          ? 'Start chatting'
                          : item.lastMessageMine == true
                          ? 'You: $lastMessage'
                          : lastMessage;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 9),
                        color: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 5,
                          ),
                          leading: buildAvatar(item.other?.photo, displayName),
                          title: Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          trailing: unread > 0
                              ? CircleAvatar(
                                  radius: 12,
                                  backgroundColor: primaryColor,
                                  child: Text(
                                    '$unread',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.chevron_right,
                                  color: Colors.grey,
                                ),
                          onTap: () async {
                            if (item.id == null) return;

                            await Get.to(
                              () => IndividualChatView(
                                conversationId: item.id!,
                                name: displayName,
                                photo: item.other?.photo,
                              ),
                            );

                            await controller.loadChat();
                          },
                        ),
                      );
                    }),
                  ],
                ),
        ),

        // Floating new message button
        floatingActionButton: FloatingActionButton(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: const CircleBorder(),
          onPressed: _showContactsBottomSheet,
          child: const Icon(Icons.chat_bubble_rounded, size: 24),
        ),
      );
    });
  }

  // Contacts bottom sheet
  void _showContactsBottomSheet() {
    controller.searchController.clear();

    Get.bottomSheet(
      Container(
        height: Get.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),

            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                children: [
                  Text(
                    'New Message',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: controller.searchController,
                decoration: InputDecoration(
                  hintText: 'Search contacts...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF5F6FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: Obx(() {
                final contacts = controller.filteredContacts;

                if (contacts.isEmpty) {
                  return const Center(
                    child: Text(
                      'No contacts found',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final person = contacts[index];

                    final displayName = person.name?.trim().isNotEmpty == true
                        ? person.name!.trim()
                        : 'Unknown';

                    final role = person.role?.trim().isNotEmpty == true
                        ? person.role!.trim()
                        : 'Staff';
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () async {
                          if (person.id == null) return;

                          final id = await controller.openConversation(
                            person.id!,
                          );

                          if (id == null) return;

                          Get.back();

                          await Get.to(
                            () => IndividualChatView(
                              conversationId: id,
                              name: displayName,
                              photo: person.photo,
                            ),
                          );

                          await controller.loadChat();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              buildAvatar(person.photo, displayName),
                              const SizedBox(width: 12),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      displayName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      role,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(
                                Icons.chat_bubble_outline,
                                color: primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
      enableDrag: true,
    );
  }

  Widget _emptySection({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
