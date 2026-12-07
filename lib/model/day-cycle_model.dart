class DayCycleModel {
    DayCycleModel({
        required this.dayCount,
        required this.cycleCount,
    });

    final int? dayCount;
    final int? cycleCount;

    factory DayCycleModel.fromJson(Map<String, dynamic> json){ 
        return DayCycleModel(
            dayCount: json["dayCount"],
            cycleCount: json["cycleCount"],
        );
    }

}
