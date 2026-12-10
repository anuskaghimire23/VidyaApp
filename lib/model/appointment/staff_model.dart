class StaffModel {
    StaffModel({
        required this.success,
        required this.data,
    });

    final bool? success;
    final List<Datum> data;

    factory StaffModel.fromJson(Map<String, dynamic> json){ 
        return StaffModel(
            success: json["success"],
            data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        );
    }

}

class Datum {
    Datum({
        required this.id,
        required this.name,
        required this.role,
        required this.kind,
        required this.photo,
        required this.needsSlot,
    });

    final int? id;
    final String? name;
    final String? role;
    final String? kind;
    final dynamic photo;
    final bool? needsSlot;

    factory Datum.fromJson(Map<String, dynamic> json){ 
        return Datum(
            id: json["id"],
            name: json["name"],
            role: json["role"],
            kind: json["kind"],
            photo: json["photo"],
            needsSlot: json["needs_slot"],
        );
    }

}
