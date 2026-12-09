
import 'package:dio/dio.dart';

import 'package:vidya_app/model/chat_contact_model.dart';
import 'package:vidya_app/model/chat_message_model.dart';
import 'package:vidya_app/model/conversation_model.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class ChatService {
  final Dio dio;

  ChatService({Dio? dio})
      : dio = (dio != null && dio.options.baseUrl.isNotEmpty)
            ? dio
            : DioConnection.dio;

  // Get chat contacts
  Future<ChatContactModel> getChatContacts() async {
    final response = await dio.get('chat/contacts');
    final body = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{'data': response.data};
    return ChatContactModel.fromJson(body);
  }

  // Get conversations
  Future<ChatConversationModel> getChatConversations() async {
    final response = await dio.get('chat/conversations');
    final body = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{'data': response.data};
    return ChatConversationModel.fromJson(body);
  }

  // Open or create conversation
  Future<int> openConversation(int userId) async {
    final response = await dio.post(
      'chat/conversations',
      data: {
        'user_id': userId,
      },
    );

    final body = response.data;
    int? conversationId;
    if (body is Map) {
      final data = body['data'];
      if (data is Map) {
        conversationId = _toInt(data['id'] ?? data['conversation']?['id']);
      } else {
        conversationId = _toInt(body['id']);
      }
    }

    if (conversationId == null) {
      throw Exception('Conversation ID not found in response');
    }

    return conversationId;
  }

  // Get messages
  Future<ChatMessageModel> getChatMessages(
    int conversationId, {
    int? afterId,
  }) async {
    final response = await dio.get(
      'chat/conversations/$conversationId/messages',
      queryParameters: afterId == null ? null : {'after_id': afterId},
    );

    final body = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{'data': response.data};
    return ChatMessageModel.fromJson(body);
  }

  // Send message
  Future<ChatMessage> sendChatMessage(
    int conversationId,
    String message, {
    List<String>? filePaths,
  }) async {
    final Map<String, dynamic> formMap = {
      'body': message,
    };

    if (filePaths != null && filePaths.isNotEmpty) {
      final multipartFiles = <MultipartFile>[];
      for (final path in filePaths) {
        multipartFiles.add(await MultipartFile.fromFile(path));
      }
      formMap['files[]'] = multipartFiles;
    }

    final response = await dio.post(
      'chat/conversations/$conversationId/messages',
      data: FormData.fromMap(formMap),
      options: Options(contentType: Headers.multipartFormDataContentType),
    );

    final body = response.data;
    dynamic msgJson = body is Map ? (body['data'] ?? body) : body;
    if (msgJson is Map && msgJson['message'] is Map) {
      msgJson = msgJson['message'];
    }

    return ChatMessage.fromJson(Map<String, dynamic>.from(msgJson));
  }

  // Get unread count
  Future<int> getUnreadCount() async {
    final response = await dio.get('chat/unread-count');
    final body = response.data;

    if (body is Map) {
      final data = body['data'];
      if (data is Map) {
        return _toInt(
              data['unread'] ?? data['unread_count'] ?? data['count'],
            ) ??
            0;
      }
      if (data != null) {
        return _toInt(data) ?? 0;
      }
      return _toInt(
            body['unread'] ?? body['unread_count'] ?? body['count'],
          ) ??
          0;
    }

    return _toInt(body) ?? 0;
  }

  int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}
