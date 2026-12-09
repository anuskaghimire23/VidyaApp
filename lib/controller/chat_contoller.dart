
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:vidya_app/model/chat_contact_model.dart';
import 'package:vidya_app/model/conversation_model.dart';
import 'package:vidya_app/model/chat_message_model.dart';
import 'package:vidya_app/service/chat_service.dart';

class ChatController extends GetxController {
  final ChatService service;

  ChatController({required this.service});

  // Chat contacts
  final contacts = <ChatContactDatum>[].obs;

  // Conversations
  final conversations = <ChatConversationDatum>[].obs;

  // Messages
  final messages = <ChatMessage>[].obs;

  // Observable states
  final unreadCount = 0.obs;
  final isLoading = false.obs;
  final isMessagesLoading = false.obs;
  final isSending = false.obs;
  final canSend = true.obs;
  final selectedFilePaths = <String>[].obs;

  // Message input
  final messageController = TextEditingController();

  // Message polling
  Timer? messageTimer;
  int? currentConversationId;
  bool isPolling = false;

  void addAttachments(List<String> paths) {
    for (final path in paths) {
      if (path.trim().isNotEmpty && !selectedFilePaths.contains(path)) {
        selectedFilePaths.add(path);
      }
    }
  }

  void removeAttachmentAt(int index) {
    if (index >= 0 && index < selectedFilePaths.length) {
      selectedFilePaths.removeAt(index);
    }
  }

  // LOAD CONTACTS AND CONVERSATIONS
  Future<void> loadChat() async {
    try {
      isLoading.value = true;

      debugPrint('Loading chat data...');

      final results = await Future.wait([
        service.getChatContacts(),
        service.getChatConversations(),
        service.getUnreadCount(),
      ]);

      final contactResult = results[0] as ChatContactModel;
      final conversationResult =
          results[1] as ChatConversationModel;
      final unreadResult = results[2] as int;

      contacts.assignAll(contactResult.data);
      conversations.assignAll(conversationResult.data);
      unreadCount.value = unreadResult;

      debugPrint('Contacts: ${contacts.length}');
      debugPrint('Conversations: ${conversations.length}');
      debugPrint('Unread: ${unreadCount.value}');
    } catch (e, stackTrace) {
      debugPrint('CHAT LOAD ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar('Error', 'Unable to load chats');
    } finally {
      isLoading.value = false;
    }
  }

  // OPEN OR CREATE CONVERSATION
  Future<int?> openConversation(int userId) async {
    try {
      return await service.openConversation(userId);
    } catch (e) {
      debugPrint('OPEN CONVERSATION ERROR: $e');

      Get.snackbar('Error', 'Unable to open conversation');
      return null;
    }
  }

  // LOAD MESSAGES
  Future<void> loadMessages(int conversationId) async {
    try {
      stopPolling();

      currentConversationId = conversationId;
      isMessagesLoading.value = true;
      messages.clear();
      selectedFilePaths.clear();
      canSend.value = true;

      final result = await service.getChatMessages(conversationId);

      if (currentConversationId != conversationId) return;

      messages.assignAll(result.messages);
      canSend.value = result.canSend;

      startPolling();
      await getUnreadCount();
    } catch (e, stackTrace) {
      debugPrint('LOAD MESSAGES ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar('Error', 'Unable to load messages');
    } finally {
      if (currentConversationId == conversationId) {
        isMessagesLoading.value = false;
      }
    }
  }

  // START POLLING
  void startPolling() {
    messageTimer?.cancel();

    messageTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => getNewMessages(),
    );
  }

  // GET NEW MESSAGES
  Future<void> getNewMessages() async {
    final conversationId = currentConversationId;

    if (conversationId == null || isPolling) return;

    try {
      isPolling = true;

      final int? lastId = messages
          .map((m) => m.id)
          .whereType<int>()
          .fold<int?>(null, (prev, id) => prev == null || id > prev ? id : prev);

      final result = await service.getChatMessages(
        conversationId,
        afterId: lastId,
      );

      if (currentConversationId != conversationId) return;

      bool addedNew = false;
      for (final message in result.messages) {
        if (message.id == null ||
            !messages.any((item) => item.id == message.id)) {
          messages.add(message);
          addedNew = true;
        }
      }

      canSend.value = result.canSend;
      if (addedNew) {
        await getUnreadCount();
      }
    } catch (e) {
      debugPrint('MESSAGE POLLING ERROR: $e');
    } finally {
      isPolling = false;
    }
  }

  // SEND MESSAGE
  Future<void> sendMessage() async {
    final text = messageController.text.trim();
    final files = selectedFilePaths.toList();
    final conversationId = currentConversationId;

    if ((text.isEmpty && files.isEmpty) ||
        conversationId == null ||
        isSending.value ||
        !canSend.value) {
      return;
    }

    try {
      isSending.value = true;

      final message = await service.sendChatMessage(
        conversationId,
        text,
        filePaths: files,
      );

      if (currentConversationId != conversationId) return;

      if (message.id == null ||
          !messages.any((item) => item.id == message.id)) {
        messages.add(message);
      }

      messageController.clear();
      selectedFilePaths.clear();
      await getUnreadCount();
    } catch (e, stackTrace) {
      debugPrint('SEND MESSAGE ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar('Error', 'Message could not be sent');
    } finally {
      isSending.value = false;
    }
  }

  // UNREAD COUNT
  Future<void> getUnreadCount() async {
    try {
      unreadCount.value = await service.getUnreadCount();
    } catch (e) {
      debugPrint('UNREAD COUNT ERROR: $e');
    }
  }

  // STOP POLLING
  void stopPolling({bool clearConversation = false}) {
    messageTimer?.cancel();
    messageTimer = null;
    if (clearConversation) {
      currentConversationId = null;
    }
  }

  @override
  void onClose() {
    stopPolling(clearConversation: true);
    messageController.dispose();
    super.onClose();
  }
}
