class AppointmentAvailabilityModel {
    AppointmentAvailabilityModel({
        required this.success,
        required this.data,
    });

    final bool? success;
    final Data? data;

    factory AppointmentAvailabilityModel.fromJson(Map<String, dynamic> json){ 
        return AppointmentAvailabilityModel(
            success: json["success"],
            data: json["data"] == null ? null : Data.fromJson(json["data"]),
        );
    }

}

class Data {
    Data({
        required this.staffId,
        required this.needsSlot,
        required this.days,
    });

    final int? staffId;
    final bool? needsSlot;
    final List<Day> days;

    factory Data.fromJson(Map<String, dynamic> json){ 
        return Data(
            staffId: json["staff_id"],
            needsSlot: json["needs_slot"],
            days: json["days"] == null ? [] : List<Day>.from(json["days"]!.map((x) => Day.fromJson(x))),
        );
    }

}

class Day {
    Day({
        required this.date,
        required this.day,
        required this.label,
        required this.available,
        required this.slots,
    });

    final DateTime? date;
    final String? day;
    final String? label;
    final bool? available;
    final List<Slot> slots;

    factory Day.fromJson(Map<String, dynamic> json){ 
        return Day(
            date: DateTime.tryParse(json["date"] ?? ""),
            day: json["day"],
            label: json["label"],
            available: json["available"],
            slots: json["slots"] == null ? [] : List<Slot>.from(json["slots"]!.map((x) => Slot.fromJson(x))),
        );
    }

}

class Slot {
    Slot({
        required this.start,
        required this.end,
        required this.label,
        required this.available,
    });

    final String? start;
    final String? end;
    final String? label;
    final bool? available;

    factory Slot.fromJson(Map<String, dynamic> json){ 
        return Slot(
            start: json["start"],
            end: json["end"],
            label: json["label"],
            available: json["available"],
        );
    }

}
