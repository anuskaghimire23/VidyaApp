
import 'package:dio/dio.dart';

import 'package:vidya_app/model/chat_contact_model.dart';
import 'package:vidya_app/model/chat_message_model.dart';
import 'package:vidya_app/model/conversation_model.dart';
import 'package:vidya_app/model/message_model.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class MessageService {
  final Dio dio;

  MessageService({Dio? dio})
      : dio = (dio != null && dio.options.baseUrl.isNotEmpty)
            ? dio
            : DioConnection.dio;

  // ANNOUNCEMENTS: GET /message
  Future<MessageModel> getAnnouncements() async {
    final response = await dio.get('message');

    final body = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{'data': response.data};

    return MessageModel.fromJson(body);
  }

  // ANNOUNCEMENT DETAILS: GET /message/{id}
  Future<Datum> getAnnouncementDetails(int id) async {
    final response = await dio.get('message/$id');

    final body = response.data;

    if (body is Map) {
      dynamic data = body['data'] ?? body;

      // Some APIs return data inside another data object.
      if (data is Map && data['message'] is Map) {
        data = data['message'];
      }

      if (data is Map) {
        return Datum.fromJson(Map<String, dynamic>.from(data));
      }
    }

    throw Exception('Invalid announcement details response.');
  }

  // CHAT CONTACTS
  Future<ChatContactModel> getChatContacts() async {
    final response = await dio.get('chat/contacts');

    final body = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{'data': response.data};

    return ChatContactModel.fromJson(body);
  }

  // CHAT CONVERSATIONS
  Future<ChatConversationModel> getChatConversations() async {
    final response = await dio.get('chat/conversations');

    final body = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{'data': response.data};

    return ChatConversationModel.fromJson(body);
  }

  // OPEN OR CREATE CONVERSATION
  Future<int> openConversation(int userId) async {
    final response = await dio.post(
      'chat/conversations',
      data: {'user_id': userId},
    );

    final body = response.data;
    int? conversationId;

    if (body is Map) {
      final data = body['data'];

      if (data is Map) {
        final conversation = data['conversation'];

        conversationId = _toInt(
          data['id'] ??
              (conversation is Map ? conversation['id'] : null),
        );
      } else {
        conversationId = _toInt(body['id']);
      }
    }

    if (conversationId == null) {
      throw Exception('Conversation ID not found in response');
    }

    return conversationId;
  }

  // GET CHAT MESSAGES
  Future<ChatMessageModel> getChatMessages(
    int conversationId, {
    int? afterId,
  }) async {
    final response = await dio.get(
      'chat/conversations/$conversationId/messages',
      queryParameters:
          afterId == null ? null : {'after_id': afterId},
    );

    final body = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{'data': response.data};

    return ChatMessageModel.fromJson(body);
  }

  // SEND CHAT MESSAGE
  Future<ChatMessage> sendChatMessage(
    int conversationId,
    String message, {
    List<String>? filePaths,
  }) async {
    final formMap = <String, dynamic>{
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
      options: Options(
        contentType: Headers.multipartFormDataContentType,
      ),
    );

    final body = response.data;
    dynamic messageJson =
        body is Map ? (body['data'] ?? body) : body;

    if (messageJson is Map &&
        messageJson['message'] is Map) {
      messageJson = messageJson['message'];
    }

    if (messageJson is! Map) {
      throw Exception('Invalid message response');
    }

    return ChatMessage.fromJson(
      Map<String, dynamic>.from(messageJson),
    );
  }

  // UNREAD COUNT
  Future<int> getUnreadCount() async {
    final response = await dio.get('chat/unread-count');
    final body = response.data;

    if (body is Map) {
      final data = body['data'];

      if (data is Map) {
        return _toInt(
              data['unread'] ??
                  data['unread_count'] ??
                  data['count'],
            ) ??
            0;
      }

      if (data != null) return _toInt(data) ?? 0;

      return _toInt(
            body['unread'] ??
                body['unread_count'] ??
                body['count'],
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
