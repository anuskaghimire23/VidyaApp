class LoginModel {
    LoginModel({
        required this.accessToken,
        required this.refreshToken,
        required this.tokenType,
        required this.expiresIn,
        required this.user,
    });

    final String? accessToken;
    final String? refreshToken;
    final String? tokenType;
    final int? expiresIn;
    final User? user;

    factory LoginModel.fromJson(Map<String, dynamic> json){ 
        return LoginModel(
            accessToken: json["access_token"],
            refreshToken: json["refresh_token"],
            tokenType: json["token_type"],
            expiresIn: json["expires_in"],
            user: json["user"] == null ? null : User.fromJson(json["user"]),
        );
    }

}

class User {
    User({
        required this.id,
        required this.firstName,
        required this.lastName,
        required this.name,
        required this.role,
        required this.photo,
    });

    final int? id;
    final String? firstName;
    final String? lastName;
    final String? name;
    final String? role;
    final dynamic photo;

    factory User.fromJson(Map<String, dynamic> json){ 
        return User(
            id: json["id"],
            firstName: json["first_name"],
            lastName: json["last_name"],
            name: json["name"],
            role: json["role"],
            photo: json["photo"],
        );
    }

}
