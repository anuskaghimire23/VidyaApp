
class ChatMessageModel {
  final bool? success;
  final List<ChatMessage> messages;
  final bool canSend;
  final int? seenUpTo;

  ChatMessageModel({
    this.success,
    required this.messages,
    required this.canSend,
    this.seenUpTo,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final Map<String, dynamic> dataMap = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};

    final dynamic rawMessages = rawData is List
        ? rawData
        : (dataMap['messages'] ?? json['messages'] ?? []);

    final List<ChatMessage> parsedMessages = [];
    if (rawMessages is List) {
      for (final item in rawMessages) {
        if (item is Map) {
          parsedMessages.add(
            ChatMessage.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return ChatMessageModel(
      success: _toBool(json['success']),
      canSend: _toBool(dataMap['can_send'] ?? json['can_send']) ?? true,
      seenUpTo: _toInt(dataMap['seen_up_to'] ?? json['seen_up_to']),
      messages: parsedMessages,
    );
  }
}

class ChatMessage {
  final int? id;
  final int? conversationId;
  final int? senderId;
  final bool? mine;
  final String? body;
  final List<dynamic> files;
  final DateTime? createdAt;
  final DateTime? readAt;

  ChatMessage({
    this.id,
    this.conversationId,
    this.senderId,
    this.mine,
    this.body,
    required this.files,
    this.createdAt,
    this.readAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['files'];
    return ChatMessage(
      id: _toInt(json['id']),
      conversationId: _toInt(json['conversation_id']),
      senderId: _toInt(json['sender_id']),
      mine: _toBool(json['mine']),
      body: json['body']?.toString(),
      files: rawFiles is List ? List<dynamic>.from(rawFiles) : const [],
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      readAt: json['read_at'] == null
          ? null
          : DateTime.tryParse(json['read_at'].toString()),
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

bool? _toBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().toLowerCase().trim();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}
