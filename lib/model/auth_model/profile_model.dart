class ProfileModel {
    ProfileModel({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.fullname,
        required this.photo,
        required this.email,
        required this.reg,
        required this.rollno,
        required this.blood,
        required this.doben,
        required this.dobnp,
        required this.phone,
        required this.mobile,
        required this.address,
        required this.issue,
        required this.disability,
        required this.allergy,
        required this.parenta,
        required this.parentacontact,
        required this.parentb,
        required this.parentbcontact,
        required this.transport,
        required this.busId,
        required this.busName,
        required this.gpstoken,
        required this.status,
        required this.grade,
    });

    final int? id;
    final String? firstName;
    final String? lastName;
    final String? fullname;
    final String? photo;
    final String? email;
    final String? reg;
    final String? rollno;
    final String? blood;
    final DateTime? doben;
    final DateTime? dobnp;
    final String? phone;
    final String? mobile;
    final String? address;
    final String? issue;
    final String? disability;
    final String? allergy;
    final String? parenta;
    final String? parentacontact;
    final String? parentb;
    final String? parentbcontact;
    final String? transport;
    final String? busId;
    final String? busName;
    final String? gpstoken;
    final int? status;
    final Grade? grade;

    factory ProfileModel.fromJson(Map<String, dynamic> json) {
        final Map<String, dynamic> data =
            (json["id"] == null && json["data"] is Map<String, dynamic>)
                ? json["data"] as Map<String, dynamic>
                : json;

        return ProfileModel(
            id: _toInt(data["id"]),
            firstName: data["first_name"]?.toString(),
            lastName: data["last_name"]?.toString(),
            fullname: data["fullname"]?.toString(),
            photo: data["photo"]?.toString(),
            email: data["email"]?.toString(),
            reg: data["reg"]?.toString(),
            rollno: data["rollno"]?.toString(),
            blood: data["blood"]?.toString(),
            doben: DateTime.tryParse(data["doben"]?.toString() ?? ""),
            dobnp: DateTime.tryParse(data["dobnp"]?.toString() ?? ""),
            phone: data["phone"]?.toString(),
            mobile: data["mobile"]?.toString(),
            address: data["address"]?.toString(),
            issue: data["issue"]?.toString(),
            disability: data["disability"]?.toString(),
            allergy: data["allergy"]?.toString(),
            parenta: data["parenta"]?.toString(),
            parentacontact: data["parentacontact"]?.toString(),
            parentb: data["parentb"]?.toString(),
            parentbcontact: data["parentbcontact"]?.toString(),
            transport: data["transport"]?.toString(),
            busId: data["bus_id"]?.toString(),
            busName: data["bus_name"]?.toString(),
            gpstoken: data["gpstoken"]?.toString(),
            status: _toInt(data["status"]),
            grade: data["grade"] is Map<String, dynamic>
                ? Grade.fromJson(data["grade"] as Map<String, dynamic>)
                : null,
        );
    }

}

int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
}

class Grade {
    Grade({
        required this.id,
        required this.name,
        required this.section,
        required this.batchId,
    });

    final int? id;
    final String? name;
    final String? section;
    final int? batchId;

    factory Grade.fromJson(Map<String, dynamic> json) {
        return Grade(
            id: _toInt(json["id"]),
            name: json["name"]?.toString(),
            section: json["section"]?.toString(),
            batchId: _toInt(json["batch_id"]),
        );
    }

}
