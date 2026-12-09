
class ChatContactModel {
  ChatContactModel({
    required this.success,
    required this.data,
  });

  final bool? success;
  final List<ChatContactDatum> data;

  factory ChatContactModel.fromJson(Map<String, dynamic> json) {
    final rawData = json["data"];
    final List<ChatContactDatum> items = [];

    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map) {
          items.add(
            ChatContactDatum.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return ChatContactModel(
      success: _toBool(json["success"]),
      data: items,
    );
  }
}

class ChatContactDatum {
  ChatContactDatum({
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

  factory ChatContactDatum.fromJson(Map<String, dynamic> json) {
    return ChatContactDatum(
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
