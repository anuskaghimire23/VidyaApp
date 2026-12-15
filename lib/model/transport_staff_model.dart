class TransportStaffModel {
  final int id;
  final String name;
  final String contact;
  final String role;

  TransportStaffModel({
    required this.id,
    required this.name,
    required this.contact,
    required this.role,
  });

  factory TransportStaffModel.fromJson(Map<String, dynamic> json) {
    return TransportStaffModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      contact: json['contact'] ?? '',
      role: json['role'] ?? '',
    );
  }
}