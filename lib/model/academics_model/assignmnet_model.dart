class AssignmentModel {
    AssignmentModel({
        required this.id,
        required this.title,
        required this.instruction,
        required this.files,
        required this.duedate,
        required this.point,
        required this.subject,
        required this.createdAt,
        required this.updatedAt,
        required this.creator,
    });

    final int? id;
    final String? title;
    final String? instruction;
    final List<String> files;
    final DateTime? duedate;
    final dynamic point;
    final Subject? subject;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final Creator? creator;

    factory AssignmentModel.fromJson(Map<String, dynamic> json){ 
        return AssignmentModel(
            id: json["id"],
            title: json["title"],
            instruction: json["instruction"],
            files: json["files"] == null ? [] : List<String>.from(json["files"]!.map((x) => x)),
            duedate: DateTime.tryParse(json["duedate"] ?? ""),
            point: json["point"],
            subject: json["subject"] == null ? null : Subject.fromJson(json["subject"]),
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

class Subject {
    Subject({
        required this.id,
        required this.code,
        required this.name,
    });

    final int? id;
    final String? code;
    final String? name;

    factory Subject.fromJson(Map<String, dynamic> json){ 
        return Subject(
            id: json["id"],
            code: json["code"],
            name: json["name"],
        );
    }

}
