class LoginModel {
  LoginModel({
    this.accessToken,
    this.refreshToken,
    this.tokenType,
    this.expiresIn,
    this.user,
  });

  final String? accessToken;
  final String? refreshToken;
  final String? tokenType;
  final int? expiresIn;
  final User? user;

  factory LoginModel.fromJson(Map<String, dynamic> json) {
    // Supports direct and nested response formats.
    final Map<String, dynamic> data =
        json["data"] is Map
            ? Map<String, dynamic>.from(json["data"])
            : json;

    return LoginModel(
      accessToken: data["access_token"]?.toString(),
      refreshToken: data["refresh_token"]?.toString(),
      tokenType: data["token_type"]?.toString(),
      expiresIn: int.tryParse(data["expires_in"]?.toString() ?? ""),
      user: data["user"] is Map
          ? User.fromJson(
              Map<String, dynamic>.from(data["user"]),
            )
          : null,
    );
  }
}

class User {
  User({
    this.id,
    this.firstName,
    this.lastName,
    this.name,
    this.role,
    this.photo,
  });

  final int? id;
  final String? firstName;
  final String? lastName;
  final String? name;
  final String? role;
  final dynamic photo;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.tryParse(json["id"]?.toString() ?? ""),
      firstName: json["first_name"]?.toString(),
      lastName: json["last_name"]?.toString(),
      name: json["name"]?.toString(),
      role: json["role"]?.toString(),
      photo: json["photo"],
    );
  }
}