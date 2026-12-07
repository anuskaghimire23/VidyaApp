class AssignmentResourceModel {
    AssignmentResourceModel({
        required this.id,
        required this.type,
        required this.title,
        required this.instruction,
        required this.files,
        required this.duedate,
        required this.point,
        required this.subjectId,
        required this.subjectName,
        required this.subjectCode,
        required this.createdAt,
        required this.updatedAt,
        required this.creator,
    });

    final int? id;
    final String? type;
    final String? title;
    final String? instruction;
    final List<String> files;
    final DateTime? duedate;
    final dynamic point;
    final int? subjectId;
    final String? subjectName;
    final String? subjectCode;
    final DateTime? createdAt;
    final DateTime? updatedAt;
    final Creator? creator;

    factory AssignmentResourceModel.fromJson(Map<String, dynamic> json){ 
        return AssignmentResourceModel(
            id: json["id"],
            type: json["type"],
            title: json["title"],
            instruction: json["instruction"],
            files: json["files"] == null ? [] : List<String>.from(json["files"]!.map((x) => x)),
            duedate: DateTime.tryParse(json["duedate"] ?? ""),
            point: json["point"],
            subjectId: json["subject_id"],
            subjectName: json["subject_name"],
            subjectCode: json["subject_code"],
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
