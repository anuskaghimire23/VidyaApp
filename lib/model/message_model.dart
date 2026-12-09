class MessageModel {
    MessageModel({
        required this.success,
        required this.data,
    });

    final bool? success;
    final List<Datum> data;

    factory MessageModel.fromJson(Map<String, dynamic> json){ 
        return MessageModel(
            success: json["success"],
            data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        );
    }

}

class Datum {
    Datum({
        required this.id,
        required this.title,
        required this.detail,
        required this.files,
        required this.type,
        required this.createdBy,
        required this.updatedBy,
        required this.status,
        required this.createdAt,
        required this.updatedAt,
        required this.creator,
    });

    final int? id;
    final String? title;
    final String? detail;
    final dynamic files;
    final String? type;
    final int? createdBy;
    final int? updatedBy;
    final int? status;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final Creator? creator;

    factory Datum.fromJson(Map<String, dynamic> json){ 
        return Datum(
            id: json["id"],
            title: json["title"],
            detail: json["detail"],
            files: json["files"],
            type: json["type"],
            createdBy: json["created_by"],
            updatedBy: json["updated_by"],
            status: json["status"],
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
        required this.photo,
    });

    final int? id;
    final String? firstName;
    final String? lastName;
    final String? role;
    final dynamic photo;

    factory Creator.fromJson(Map<String, dynamic> json){ 
        return Creator(
            id: json["id"],
            firstName: json["first_name"],
            lastName: json["last_name"],
            role: json["role"],
            photo: json["photo"],
        );
    }

}
