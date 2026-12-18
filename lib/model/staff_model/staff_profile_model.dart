
class StaffProfileModel {
  final bool success;
  final String component;
  final bool mustVerifyEmail;
  final dynamic status;
  final StaffProfile? profile;

  StaffProfileModel({
    required this.success,
    required this.component,
    required this.mustVerifyEmail,
    this.status,
    this.profile,
  });

  factory StaffProfileModel.fromJson(Map<String, dynamic> json) {
    final data = json["data"] is Map
        ? Map<String, dynamic>.from(json["data"])
        : <String, dynamic>{};

    return StaffProfileModel(
      success: json["success"] == true,
      component: json["component"]?.toString() ?? "",
      mustVerifyEmail: data["mustVerifyEmail"] == true,
      status: data["status"],
      profile: data["profile"] is Map
          ? StaffProfile.fromJson(
              Map<String, dynamic>.from(data["profile"]),
            )
          : null,
    );
  }
}

class StaffProfile {
  final int? id;
  final String? dobEn;
  final String? dobNp;
  final String? phone;
  final String? mobile;
  final String? address;
  final String? issue;
  final String? disability;
  final String? allergy;
  final String? parentA;
  final String? parentAContact;
  final String? parentB;
  final String? parentBContact;
  final int? status;
  final int? userId;

  StaffProfile({
    this.id,
    this.dobEn,
    this.dobNp,
    this.phone,
    this.mobile,
    this.address,
    this.issue,
    this.disability,
    this.allergy,
    this.parentA,
    this.parentAContact,
    this.parentB,
    this.parentBContact,
    this.status,
    this.userId,
  });

  factory StaffProfile.fromJson(Map<String, dynamic> json) {
    return StaffProfile(
      id: int.tryParse(json["id"]?.toString() ?? ""),
      dobEn: json["doben"]?.toString(),
      dobNp: json["dobnp"]?.toString(),
      phone: json["phone"]?.toString(),
      mobile: json["mobile"]?.toString(),
      address: json["address"]?.toString(),
      issue: json["issue"]?.toString(),
      disability: json["disability"]?.toString(),
      allergy: json["allergy"]?.toString(),
      parentA: json["parenta"]?.toString(),
      parentAContact: json["parentacontact"]?.toString(),
      parentB: json["parentb"]?.toString(),
      parentBContact: json["parentbcontact"]?.toString(),
      status: int.tryParse(json["status"]?.toString() ?? ""),
      userId: int.tryParse(json["user_id"]?.toString() ?? ""),
    );
  }
}
