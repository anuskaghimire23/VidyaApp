import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vidya_app/controller/chat_contoller.dart';
import 'package:vidya_app/model/chat_message_model.dart';

class IndividualChatView extends StatefulWidget {
  final int conversationId;
  final String name;

  const IndividualChatView({
    super.key,
    required this.conversationId,
    required this.name,
  });

  @override
  State<IndividualChatView> createState() => _IndividualChatViewState();
}

class _IndividualChatViewState extends State<IndividualChatView> {
  final controller = Get.find<ChatController>();
  final scrollController = ScrollController();
  final imagePicker = ImagePicker();
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadMessages(widget.conversationId);
    });
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _pickAttachments() async {
    try {
      final images = await imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        controller.addAttachments(images.map((e) => e.path).toList());
      }
    } catch (_) {
      Get.snackbar('Error', 'Unable to pick files');
    }
  }

  @override
  void dispose() {
    controller.stopPolling(clearConversation: true);
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: Text(widget.name),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.isMessagesLoading.value &&
                  controller.messages.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.messages.length != _lastMessageCount) {
                _lastMessageCount = controller.messages.length;
                scrollToBottom();
              }

              if (controller.messages.isEmpty) {
                return const Center(
                  child: Text('Start your conversation'),
                );
              }

              return ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: controller.messages.length,
                itemBuilder: (context, index) {
                  final message = controller.messages[index];

                  return _messageBubble(message);
                },
              );
            }),
          ),

          Obx(() {
            if (!controller.canSend.value) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('This conversation is read-only'),
              );
            }

            return Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (controller.selectedFilePaths.isNotEmpty)
                    SizedBox(
                      height: 62,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.selectedFilePaths.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final path = controller.selectedFilePaths[index];
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  File(path),
                                  width: 56,
                                  height: 56,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 56,
                                    height: 56,
                                    color: const Color(0xFFF1F0F5),
                                    child: const Icon(Icons.insert_drive_file),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () =>
                                      controller.removeAttachmentAt(index),
                                  child: const CircleAvatar(
                                    radius: 9,
                                    backgroundColor: Colors.black54,
                                    child: Icon(
                                      Icons.close,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  if (controller.selectedFilePaths.isNotEmpty)
                    const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _pickAttachments,
                        icon: const Icon(
                          Icons.attach_file,
                          color: Color(0xFF35419B),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: controller.messageController,
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Type a message...',
                            filled: true,
                            fillColor: const Color(0xFFF1F0F5),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Obx(() => CircleAvatar(
                            backgroundColor: const Color(0xFF35419B),
                            child: IconButton(
                              onPressed: controller.isSending.value
                                  ? null
                                  : () async {
                                      await controller.sendMessage();
                                      scrollToBottom();
                                    },
                              icon: controller.isSending.value
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.send,
                                      color: Colors.white,
                                      size: 19,
                                    ),
                            ),
                          )),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String? _resolveFileUrl(dynamic file) {
    final raw = file is Map
        ? (file['url'] ?? file['path'] ?? file['file'] ?? file['name'])
            ?.toString()
        : file?.toString();
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final path = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return 'https://stggems.vidyapp.com/$path';
  }

  String _fileLabel(dynamic file) {
    if (file is Map) {
      final name = file['name'] ?? file['original_name'] ?? file['path'];
      if (name != null) return name.toString().split('/').last;
    }
    return file.toString().split('/').last;
  }

  bool _isImagePath(String url) {
    final lower = url.toLowerCase().split('?').first;
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp');
  }

  Widget _messageBubble(ChatMessage message) {
    final isMine = message.mine == true;
    final bodyText = (message.body ?? '').trim();

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isMine ? const Color(0xFF35419B) : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (message.files.isNotEmpty) ...[
              for (final file in message.files)
                Builder(
                  builder: (context) {
                    final url = _resolveFileUrl(file);
                    if (url != null && _isImagePath(url)) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            url,
                            width: 180,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Text(
                              _fileLabel(file),
                              style: TextStyle(
                                color: isMine ? Colors.white : Colors.black87,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.attach_file,
                            size: 16,
                            color: isMine ? Colors.white70 : Colors.black54,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _fileLabel(file),
                              style: TextStyle(
                                color: isMine ? Colors.white : Colors.black87,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
            if (bodyText.isNotEmpty)
              Text(
                bodyText,
                style: TextStyle(
                  color: isMine ? Colors.white : Colors.black87,
                  fontSize: 15,
                ),
              ),
            const SizedBox(height: 4),
            if (message.createdAt != null)
              Text(
                '${message.createdAt!.toLocal().hour.toString().padLeft(2, '0')}:${message.createdAt!.toLocal().minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                  color: isMine ? Colors.white70 : Colors.grey,
                  fontSize: 10,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
