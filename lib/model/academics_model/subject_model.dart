class SubjectModel {
    SubjectModel({
        required this.id,
        required this.name,
        required this.code,
        required this.startTime,
        required this.endTime,
        required this.optional,
        required this.description,
        required this.gradeId,
        required this.firstName,
        required this.lastName,
    });

    final int? id;
    final String? name;
    final String? code;
    final String? startTime;
    final String? endTime;
    final int? optional;
    final String? description;
    final int? gradeId;
    final String? firstName;
    final String? lastName;

    factory SubjectModel.fromJson(Map<String, dynamic> json) {
        final teacher = json["teacher"] is Map<String, dynamic>
            ? json["teacher"] as Map<String, dynamic>
            : null;

        return SubjectModel(
            id: _toInt(json["id"]),
            name: json["name"]?.toString(),
            code: json["code"]?.toString(),
            startTime: json["start_time"]?.toString(),
            endTime: json["end_time"]?.toString(),
            optional: _toInt(json["optional"]),
            description: json["description"]?.toString(),
            gradeId: _toInt(json["grade_id"]),
            firstName:
                (json["first_name"] ?? teacher?["first_name"])?.toString(),
            lastName: (json["last_name"] ?? teacher?["last_name"])?.toString(),
        );
    }

}

int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is bool) return value ? 1 : 0;
    return int.tryParse(value.toString());
}
