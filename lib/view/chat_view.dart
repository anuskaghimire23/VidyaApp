import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/chat_contoller.dart';

import 'individual_chat_view.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final controller = Get.find<ChatController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadChat();
    });
  }

  String? _resolvePhotoUrl(String? photo) {
    if (photo == null) return null;
    final trimmed = photo.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final path = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return 'https://stggems.vidyapp.com/$path';
  }

  String _initialFor(String? name) {
    final trimmed = (name ?? '').trim();
    if (trimmed.isEmpty) return 'C';
    return trimmed[0].toUpperCase();
  }

  Widget _buildAvatar(String? photo, String? name) {
    final photoUrl = _resolvePhotoUrl(photo);
    final initial = _initialFor(name);

    return CircleAvatar(
      backgroundColor: const Color(0xFF35419B).withValues(alpha: 0.1),
      child: photoUrl != null
          ? ClipOval(
              child: Image.network(
                photoUrl,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Text(initial),
              ),
            )
          : Text(initial),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: const Text(
          'Chat',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          Obx(
            () => Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Center(
                child: Badge(
                  isLabelVisible: controller.unreadCount.value > 0,
                  label: Text('${controller.unreadCount.value}'),
                  child: const Icon(Icons.chat_bubble_outline),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return RefreshIndicator(
          onRefresh: controller.loadChat,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Conversations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              if (controller.conversations.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('No conversations yet'),
                ),

              ...controller.conversations.map((item) {
                final displayName =
                    (item.other?.name?.trim().isNotEmpty == true)
                        ? item.other!.name!.trim()
                        : 'Chat';
                final lastMsg = item.lastMessage?.trim() ?? '';
                final subtitleText = lastMsg.isNotEmpty
                    ? (item.lastMessageMine == true
                        ? 'You: $lastMsg'
                        : lastMsg)
                    : 'Open conversation';
                final unread = item.unreadCount ?? 0;

                return Card(
                  color: Colors.white,
                  elevation: 0,
                  child: ListTile(
                    leading: _buildAvatar(item.other?.photo, displayName),
                    title: Text(
                      displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (unread > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF35419B),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$unread',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        const Icon(Icons.arrow_forward_ios, size: 16),
                      ],
                    ),
                    onTap: () async {
                      if (item.id == null) return;
                      await Get.to(
                        () => IndividualChatView(
                          conversationId: item.id!,
                          name: displayName,
                        ),
                      );
                      controller.loadChat();
                    },
                  ),
                );
              }),

              const SizedBox(height: 24),

              const Text(
                'Available Contacts',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              if (controller.contacts.isEmpty)
                const Text('No contacts available'),

              ...controller.contacts.map((person) {
                final displayName = (person.name?.trim().isNotEmpty == true)
                    ? person.name!.trim()
                    : 'Unknown';

                return Card(
                  color: Colors.white,
                  elevation: 0,
                  child: ListTile(
                    leading: _buildAvatar(person.photo, displayName),
                    title: Text(
                      displayName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      (person.role?.trim().isNotEmpty == true)
                          ? person.role!.trim()
                          : 'Staff',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () async {
                      if (person.id == null) return;
                      final id = await controller.openConversation(person.id!);

                      if (id != null) {
                        await Get.to(
                          () => IndividualChatView(
                            conversationId: id,
                            name: displayName,
                          ),
                        );

                        controller.loadChat();
                      }
                    },
                  ),
                );
              }),
            ],
          ),
        );
      }),
    );
  }
}
