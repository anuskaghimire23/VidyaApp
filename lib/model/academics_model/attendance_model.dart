class AttendanceModel {
  AttendanceModel({
    required this.year,
    required this.month,
    required this.totalDays,
    required this.totalPresent,
    required this.totalAbsent,
    this.totalLeave,
    this.totalHolidays,
    this.monthLabel,
  });

  final int? year;
  final int? month;
  final int? totalDays;
  final int? totalPresent;
  final int? totalAbsent;
  final int? totalLeave;
  final int? totalHolidays;
  final String? monthLabel;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final rawMonth = json["month"];
    return AttendanceModel(
      year: _toInt(json["year"]),
      month: _toInt(rawMonth),
      totalDays: _toInt(json["total_days"]),
      totalPresent: _toInt(json["total_present"]),
      totalAbsent: _toInt(json["total_absent"]),
      totalLeave: _toInt(
        json["total_leave"] ?? json["total_leave_days"] ?? json["leave_days"],
      ),
      totalHolidays: _toInt(
        json["total_holidays"] ?? json["total_holiday"] ?? json["holidays"],
      ),
      monthLabel: rawMonth is String && _toInt(rawMonth) == null
          ? rawMonth
          : null,
    );
  }
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
