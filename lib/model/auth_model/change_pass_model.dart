class ChangePasswordModel {
    ChangePasswordModel({
        required this.message,
    });

    final String? message;

    factory ChangePasswordModel.fromJson(Map<String, dynamic> json){ 
        return ChangePasswordModel(
            message: json["message"]?.toString(),
        );
    }

}
