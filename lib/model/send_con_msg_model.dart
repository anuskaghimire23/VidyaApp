class SendContactMessageModel {
    SendContactMessageModel({
        required this.error,
        required this.message,
    });

    final bool? error;
    final String? message;

    factory SendContactMessageModel.fromJson(Map<String, dynamic> json){ 
        return SendContactMessageModel(
            error: json["error"],
            message: json["message"],
        );
    }

}
