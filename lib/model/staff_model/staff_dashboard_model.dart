class StaffDashboardModel {
  final bool success;
  final String component;
  final List<int> gradeIds;
  final String? attdate;
  final Map<String, dynamic> dashboard;

  StaffDashboardModel({
    required this.success,
    required this.component,
    required this.gradeIds,
    this.attdate,
    required this.dashboard,
  });

  factory StaffDashboardModel.fromJson(Map<String, dynamic> json) {
    final data = json["data"] is Map
        ? Map<String, dynamic>.from(json["data"])
        : <String, dynamic>{};

    return StaffDashboardModel(
      success: json["success"] == true,
      component: json["component"]?.toString() ?? "",
      gradeIds: data["grade_ids"] is List
          ? (data["grade_ids"] as List)
              .map((e) => int.tryParse(e.toString()) ?? 0)
              .toList()
          : [],
      attdate: data["attdate"]?.toString(),
      dashboard: data["dashboard"] is Map
          ? Map<String, dynamic>.from(data["dashboard"])
          : {},
    );
  }
}