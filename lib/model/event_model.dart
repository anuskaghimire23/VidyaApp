class EventModel {
    EventModel({
        required this.id,
        required this.title,
        required this.file,
        required this.content,
        required this.opening,
        required this.closing,
        required this.timestart,
        required this.timeend,
        required this.ovenue,
        required this.cvenue,
        required this.createdAt,
        required this.updatedAt,
        required this.creator,
    });

    final int? id;
    final String? title;
    final dynamic file;
    final String? content;
    final DateTime? opening;
    final DateTime? closing;
    final String? timestart;
    final String? timeend;
    final String? ovenue;
    final String? cvenue;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final Creator? creator;

    factory EventModel.fromJson(Map<String, dynamic> json){ 
        return EventModel(
            id: json["id"],
            title: json["title"],
            file: json["file"],
            content: json["content"],
            opening: DateTime.tryParse(json["opening"] ?? ""),
            closing: DateTime.tryParse(json["closing"] ?? ""),
            timestart: json["timestart"],
            timeend: json["timeend"],
            ovenue: json["ovenue"],
            cvenue: json["cvenue"],
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
            creator: json["creator"] == null ? null : Creator.fromJson(json["creator"]),
        );
    }

}

class Creator {
    Creator({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.role,
    });

    final int? id;
    final String? firstName;
    final String? lastName;
    final String? role;

    factory Creator.fromJson(Map<String, dynamic> json){ 
        return Creator(
            id: json["id"],
            firstName: json["first_name"],
            lastName: json["last_name"],
            role: json["role"],
        );
    }

}
