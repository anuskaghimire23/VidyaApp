class LeaveModel {
    LeaveModel({
        required this.id,
        required this.status,
        required this.subject,
        required this.reason,
        required this.dateFrom,
        required this.dateTo,
        required this.createdAt,
        required this.updatedAt,
    });

    final int? id;
    final String? status;
    final String? subject;
    final String? reason;
    final DateTime? dateFrom;
    final DateTime? dateTo;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory LeaveModel.fromJson(Map<String, dynamic> json){ 
        return LeaveModel(
            id: json["id"],
            status: json["status"],
            subject: json["subject"],
            reason: json["reason"],
            dateFrom: DateTime.tryParse(json["date_from"] ?? ""),
            dateTo: DateTime.tryParse(json["date_to"] ?? ""),
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
        );
    }

}
