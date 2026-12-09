
class ChatConversationModel {
  ChatConversationModel({
    required this.success,
    required this.data,
    required this.lastMessage,
  });

  final bool? success;
  final List<ChatConversationDatum> data;
  final String? lastMessage;

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    final rawData = json["data"];
    final List<ChatConversationDatum> items = [];

    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map) {
          items.add(
            ChatConversationDatum.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return ChatConversationModel(
      success: _toBool(json["success"]),
      data: items,
      lastMessage: json["last_message"]?.toString(),
    );
  }
}

class ChatConversationDatum {
  ChatConversationDatum({
    required this.id,
    required this.other,
    required this.lastMessage,
    required this.lastMessageMine,
    required this.lastMessageAt,
    required this.unreadCount,
  });

  final int? id;
  final ChatConversationOther? other;
  final String? lastMessage;
  final bool? lastMessageMine;
  final DateTime? lastMessageAt;
  final int? unreadCount;

  factory ChatConversationDatum.fromJson(Map<String, dynamic> json) {
    final rawLast = json["last_message"];
    final String? parsedLastMessage = rawLast is Map
        ? (rawLast["body"] ?? rawLast["message"])?.toString()
        : rawLast?.toString();

    return ChatConversationDatum(
      id: _toInt(json["id"]),
      other: json["other"] is Map
          ? ChatConversationOther.fromJson(
              Map<String, dynamic>.from(json["other"]),
            )
          : null,
      lastMessage: parsedLastMessage,
      lastMessageMine: _toBool(json["last_message_mine"]),
      lastMessageAt: DateTime.tryParse(
        json["last_message_at"]?.toString() ?? "",
      ),
      unreadCount: _toInt(json["unread_count"]),
    );
  }
}

class ChatConversationOther {
  ChatConversationOther({
    required this.id,
    required this.name,
    required this.role,
    required this.photo,
    required this.grade,
    required this.rollNo,
  });

  final int? id;
  final String? name;
  final String? role;
  final String? photo;
  final dynamic grade;
  final String? rollNo;

  factory ChatConversationOther.fromJson(Map<String, dynamic> json) {
    return ChatConversationOther(
      id: _toInt(json["id"]),
      name: json["name"]?.toString(),
      role: json["role"]?.toString(),
      photo: json["photo"]?.toString(),
      grade: json["grade"],
      rollNo: json["roll_no"]?.toString(),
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
