import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageController extends GetxController {
  final GetStorage box = GetStorage();

  // Save login details
  Future<void> saveLogin(
    String token,
    String email, {
    String? refreshToken,
  }) async {
    await box.write("token", token);
    await box.write("email", email);

    if (refreshToken != null && refreshToken.isNotEmpty) {
      await box.write("refresh_token", refreshToken);
    }
  }

  // Save current user information
  Future<void> saveUser(Map<String, dynamic> user) async {
    await box.write("user", user);
  }

  // Get access token
  String? getToken() {
    return box.read<String>("token");
  }

  // Get refresh token
  String? getRefreshToken() {
    return box.read<String>("refresh_token");
  }

  // Get email
  String? getEmail() {
    return box.read<String>("email");
  }

  // Get saved user
  Map<String, dynamic>? getUser() {
    final data = box.read("user");

    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }

    return null;
  }

  // Clear complete session
  Future<void> deleteToken() async {
    await box.remove("token");
    await box.remove("refresh_token");
    await box.remove("email");
    await box.remove("user");
  }
}