class AppointmentRequestModel {
    AppointmentRequestModel({
        required this.success,
        required this.data,
    });

    final bool? success;
    final Data? data;

    factory AppointmentRequestModel.fromJson(Map<String, dynamic> json){ 
        return AppointmentRequestModel(
            success: json["success"],
            data: json["data"] == null ? null : Data.fromJson(json["data"]),
        );
    }

}

class Data {
    Data({
        required this.id,
        required this.status,
        required this.statusLabel,
        required this.date,
        required this.dateLabel,
        required this.staff,
        required this.requestedSlot,
        required this.time,
        required this.purpose,
        required this.note,
        required this.declinedReason,
        required this.createdAt,
        required this.updatedAt,
    });

    final int? id;
    final String? status;
    final String? statusLabel;
    final DateTime? date;
    final String? dateLabel;
    final Staff? staff;
    final RequestedSlot? requestedSlot;
    final dynamic time;
    final String? purpose;
    final dynamic note;
    final dynamic declinedReason;
    final DateTime? createdAt;
    final DateTime? updatedAt;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            id: json["id"],
            status: json["status"],
            statusLabel: json["status_label"],
            date: DateTime.tryParse(json["date"] ?? ""),
            dateLabel: json["date_label"],
            staff: json["staff"] == null ? null : Staff.fromJson(json["staff"]),
            requestedSlot: json["requested_slot"] == null ? null : RequestedSlot.fromJson(json["requested_slot"]),
            time: json["time"],
            purpose: json["purpose"],
            note: json["note"],
            declinedReason: json["declined_reason"],
            createdAt: DateTime.tryParse(json["created_at"] ?? ""),
            updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
        );
    }

}

class RequestedSlot {
    RequestedSlot({
        required this.start,
        required this.end,
        required this.label,
    });

    final String? start;
    final String? end;
    final String? label;

    factory RequestedSlot.fromJson(Map<String, dynamic> json){ 
        return RequestedSlot(
            start: json["start"],
            end: json["end"],
            label: json["label"],
        );
    }

}

class Staff {
    Staff({
        required this.id,
        required this.name,
        required this.role,
        required this.photo,
    });

    final int? id;
    final String? name;
    final String? role;
    final dynamic photo;

    factory Staff.fromJson(Map<String, dynamic> json){ 
        return Staff(
            id: json["id"],
            name: json["name"],
            role: json["role"],
            photo: json["photo"],
        );
    }

}
