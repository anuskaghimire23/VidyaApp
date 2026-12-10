
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:vidya_app/model/chat_contact_model.dart';
import 'package:vidya_app/model/chat_message_model.dart';
import 'package:vidya_app/model/conversation_model.dart';
import 'package:vidya_app/service/message_service.dart';

class MessageController extends GetxController {
  final MessageService service;

  MessageController({required this.service});

  // Contacts
  final contacts = <ChatContactDatum>[].obs;

  // Conversations
  final conversations = <ChatConversationDatum>[].obs;

  // Current conversation messages
  final messages = <ChatMessage>[].obs;

  // Search
  final searchController = TextEditingController();
  final searchQuery = ''.obs;

  // Loading states
  final isLoading = false.obs;
  final isMessagesLoading = false.obs;
  final isSending = false.obs;

  // Chat states
  final unreadCount = 0.obs;
  final canSend = true.obs;
  final selectedFilePaths = <String>[].obs;

  // Message input
  final messageController = TextEditingController();

  // Polling
  Timer? messageTimer;
  int? currentConversationId;
  bool isPolling = false;

  // Filter contacts by search
  List<ChatContactDatum> get filteredContacts {
    final query = searchQuery.value.trim().toLowerCase();

    if (query.isEmpty) return contacts;

    return contacts.where((person) {
      final name = (person.name ?? '').toLowerCase();
      final role = (person.role ?? '').toLowerCase();

      return name.contains(query) || role.contains(query);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();

    loadChat();

    searchController.addListener(() {
      searchQuery.value = searchController.text;
    });
  }

  // Load contacts, conversations and unread count
  Future<void> loadChat() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final results = await Future.wait([
        service.getChatContacts(),
        service.getChatConversations(),
        service.getUnreadCount(),
      ]);

      final contactResult = results[0] as ChatContactModel;
      final conversationResult = results[1] as ChatConversationModel;
      final unreadResult = results[2] as int;

      contacts.assignAll(contactResult.data);
      conversations.assignAll(conversationResult.data);
      unreadCount.value = unreadResult;

      debugPrint('Contacts: ${contacts.length}');
      debugPrint('Conversations: ${conversations.length}');
      debugPrint('Unread messages: ${unreadCount.value}');
    } catch (e, stackTrace) {
      debugPrint('CHAT LOAD ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar(
        'Error',
        'Unable to load chats. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Open or create conversation
  Future<int?> openConversation(int userId) async {
    try {
      return await service.openConversation(userId);
    } catch (e, stackTrace) {
      debugPrint('OPEN CONVERSATION ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar(
        'Error',
        'Unable to open conversation.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return null;
    }
  }

  // Load conversation messages
  Future<void> loadMessages(int conversationId) async {
    stopPolling();

    currentConversationId = conversationId;

    isMessagesLoading.value = true;
    messages.clear();
    selectedFilePaths.clear();
    messageController.clear();
    canSend.value = true;

    try {
      final result = await service.getChatMessages(conversationId);

      if (currentConversationId != conversationId) return;

      messages.assignAll(result.messages);
      canSend.value = result.canSend;

      startPolling();
      await getUnreadCount();
    } catch (e, stackTrace) {
      debugPrint('LOAD MESSAGES ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar(
        'Error',
        'Unable to load conversation messages.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (currentConversationId == conversationId) {
        isMessagesLoading.value = false;
      }
    }
  }

  // Start polling every 3 seconds
  void startPolling() {
    messageTimer?.cancel();

    messageTimer = Timer.periodic(
      const Duration(seconds: 3),
      (_) => getNewMessages(),
    );
  }

  // Fetch only new messages
  Future<void> getNewMessages() async {
    final conversationId = currentConversationId;

    if (conversationId == null || isPolling) return;

    try {
      isPolling = true;

      final lastId = messages
          .map((message) => message.id)
          .whereType<int>()
          .fold<int?>(
            null,
            (previous, id) =>
                previous == null || id > previous ? id : previous,
          );

      final result = await service.getChatMessages(
        conversationId,
        afterId: lastId,
      );

      if (currentConversationId != conversationId) return;

      bool addedNew = false;

      for (final message in result.messages) {
        final alreadyExists = message.id != null &&
            messages.any((item) => item.id == message.id);

        if (!alreadyExists) {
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

  // Send message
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

      final sentMessage = await service.sendChatMessage(
        conversationId,
        text,
        filePaths: files,
      );

      if (currentConversationId != conversationId) return;

      final alreadyExists = sentMessage.id != null &&
          messages.any((item) => item.id == sentMessage.id);

      if (!alreadyExists) {
        messages.add(sentMessage);
      }

      messageController.clear();
      selectedFilePaths.clear();

      await getUnreadCount();
    } catch (e, stackTrace) {
      debugPrint('SEND MESSAGE ERROR: $e');
      debugPrint('$stackTrace');

      Get.snackbar(
        'Error',
        'Message could not be sent.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSending.value = false;
    }
  }

  // Add selected attachments
  void addAttachments(List<String> paths) {
    for (final path in paths) {
      if (path.trim().isNotEmpty &&
          !selectedFilePaths.contains(path)) {
        selectedFilePaths.add(path);
      }
    }
  }

  // Remove attachment
  void removeAttachmentAt(int index) {
    if (index >= 0 && index < selectedFilePaths.length) {
      selectedFilePaths.removeAt(index);
    }
  }

  // Refresh unread count
  Future<void> getUnreadCount() async {
    try {
      unreadCount.value = await service.getUnreadCount();
    } catch (e) {
      debugPrint('UNREAD COUNT ERROR: $e');
    }
  }

  // Stop polling
  void stopPolling({bool clearConversation = false}) {
    messageTimer?.cancel();
    messageTimer = null;

    if (clearConversation) {
      currentConversationId = null;
    }
  }

  // Close current chat
  void closeConversation() {
    stopPolling(clearConversation: true);

    messages.clear();
    selectedFilePaths.clear();
    messageController.clear();

    isMessagesLoading.value = false;
  }

  @override
  void onClose() {
    stopPolling(clearConversation: true);

    messageController.dispose();
    searchController.dispose();

    super.onClose();
  }
}
