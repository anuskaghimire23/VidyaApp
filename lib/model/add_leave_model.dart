class AddLeaveModel {
    AddLeaveModel({
        required this.error,
        required this.message,
        required this.data,
    });

    final bool? error;
    final String? message;
    final Data? data;

    factory AddLeaveModel.fromJson(Map<String, dynamic> json){ 
        return AddLeaveModel(
            error: json["error"],
            message: json["message"],
            data: json["data"] == null ? null : Data.fromJson(json["data"]),
        );
    }

}

class Data {
    Data({
        required this.studentId,
        required this.gradeId,
        required this.subject,
        required this.reason,
        required this.dateFrom,
        required this.dateTo,
        required this.status,
        required this.updatedAt,
        required this.createdAt,
        required this.id,
    });

    final int? studentId;
    final int? gradeId;
    final String? subject;
    final String? reason;
    final DateTime? dateFrom;
    final DateTime? dateTo;
    final String? status;
    final DateTime? updatedAt;
    final DateTime? createdAt;
    final int? id;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            studentId: json["student_id"],
            gradeId: json["grade_id"],
            subject: json["subject"],
            reason: json["reason"],
            dateFrom: DateTime.tryParse(json["date_from"] ?? ""),
            dateTo: DateTime.tryParse(json["date_to"] ?? ""),
            status: json["status"],
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            id: json["id"],
        );
    }

}
