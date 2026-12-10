import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/message_controller.dart';
import 'package:vidya_app/model/chat_message_model.dart';

class IndividualChatView extends StatefulWidget {
  final int conversationId;
  final String name;
  final String? photo;

  const IndividualChatView({
    super.key,
    required this.conversationId,
    required this.name,
    this.photo,
  });

  @override
  State<IndividualChatView> createState() => _IndividualChatViewState();
}

class _IndividualChatViewState extends State<IndividualChatView> {
  late final MessageController controller;
  final ScrollController scrollController = ScrollController();

  static const Color primaryColor = Color(0xFF35419B);

  @override
  void initState() {
    super.initState();

    controller = Get.find<MessageController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadMessages(widget.conversationId);
    });
  }

  String? resolvePhotoUrl(String? photo) {
    if (photo == null || photo.trim().isEmpty) return null;

    final value = photo.trim();

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    final path = value.startsWith('/') ? value.substring(1) : value;

    return 'https://stggems.vidyapp.com/$path';
  }

  String formatTime(DateTime? date) {
    if (date == null) return '';

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  void dispose() {
    controller.closeConversation();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = resolvePhotoUrl(widget.photo);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
              child: photoUrl == null
                  ? Text(
                      widget.name.isNotEmpty
                          ? widget.name[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isMessagesLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.messages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 45,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No messages yet',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Send a message to start the conversation.',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 18,
                ),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];

                  return _messageBubble(message);
                },
              );
            }),
          ),

          // Selected attachment previews
          Obx(() {
            if (controller.selectedFilePaths.isEmpty) {
              return const SizedBox.shrink();
            }

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: Colors.white,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(controller.selectedFilePaths.length, (
                  index,
                ) {
                  final path = controller.selectedFilePaths[index];
                  final fileName = path.split('/').last;

                  return Chip(
                    avatar: const Icon(Icons.attach_file, size: 16),
                    label: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: Text(fileName, overflow: TextOverflow.ellipsis),
                    ),
                    onDeleted: () {
                      controller.removeAttachmentAt(index);
                    },
                  );
                }),
              ),
            );
          }),

          // Message input
          _buildMessageInput(),
        ],
      ),
    );
  }

 
Widget _messageBubble(ChatMessage message) {
  final isMine = message.mine == true;
  final body = message.body?.trim() ?? '';
  final hasFiles = message.files.isNotEmpty;

  return Align(
    alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.78,
      ),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: isMine ? primaryColor : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(15),
          topRight: const Radius.circular(15),
          bottomLeft: Radius.circular(isMine ? 15 : 4),
          bottomRight: Radius.circular(isMine ? 4 : 15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (body.isNotEmpty)
            Text(
              body,
              textAlign: TextAlign.left,
              softWrap: true,
              style: TextStyle(
                color: isMine ? Colors.white : Colors.black87,
                fontSize: 14,
                height: 1.4,
              ),
            ),

          if (hasFiles) ...[
            if (body.isNotEmpty) const SizedBox(height: 7),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.attach_file,
                  size: 15,
                  color: isMine ? Colors.white70 : Colors.grey,
                ),
                Text(
                  '${message.files.length} attachment(s)',
                  style: TextStyle(
                    fontSize: 11,
                    color: isMine ? Colors.white70 : Colors.grey,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 5),

          Text(
            formatTime(message.createdAt),
            style: TextStyle(
              fontSize: 10,
              color: isMine ? Colors.white70 : Colors.grey,
            ),
          ),
        ],
      ),
    ),
  );
}

      
            
             
           

  Widget _buildMessageInput() {
    return Obx(() {
      final sendingDisabled =
          controller.isSending.value || !controller.canSend.value;

      return Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEAEAEA))),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller.messageController,
                  minLines: 1,
                  maxLines: 3,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    isDense: true,
                    filled: true,
                    fillColor: const Color(0xFFF5F6FA),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Material(
                color: sendingDisabled ? Colors.grey.shade400 : primaryColor,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: sendingDisabled ? null : controller.sendMessage,
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: controller.isSending.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
