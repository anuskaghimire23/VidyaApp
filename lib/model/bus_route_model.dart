class BusRouteModel {
  final int id;
  final String busStop;
  final String pickupTime;
  final String dropTime;

  BusRouteModel({
    required this.id,
    required this.busStop,
    required this.pickupTime,
    required this.dropTime,
  });

  factory BusRouteModel.fromJson(Map<String, dynamic> json) {
    return BusRouteModel(
      id: json['id'] ?? 0,
      busStop: json['busstop']?.toString() ?? '',
      pickupTime: json['pickuptime']?.toString() ?? '',
      dropTime: json['droptime']?.toString() ?? '',
    );
  }
}