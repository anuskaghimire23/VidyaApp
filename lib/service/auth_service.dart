
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:get_storage/get_storage.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/controller/storage_controller.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class AuthService {
  static String? _cachedToken;

  static String? _getAuthToken() {
    try {
      final storedToken = StorageController().getToken();
      if (storedToken != null && storedToken.trim().isNotEmpty) {
        return storedToken.trim();
      }
    } catch (_) {}

    if (_cachedToken != null && _cachedToken!.trim().isNotEmpty) {
      return _cachedToken!.trim();
    }

    if (Get.isRegistered<AuthController>()) {
      final controllerToken =
          Get.find<AuthController>().loginModel?.accessToken;
      if (controllerToken != null && controllerToken.trim().isNotEmpty) {
        return controllerToken.trim();
      }
    }

    return null;
  }

  // LOGIN
  static Future<Response> login(
    String email,
    String password,
  ) async {
    final response = await DioConnection.dio.post(
      "login",
      data: {
        "email": email,
        "password": password,
      },
      options: Options(
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
      ),
    );

    if (response.statusCode == 200 && response.data is Map) {
      final accessToken = response.data["access_token"]?.toString();
      if (accessToken != null && accessToken.trim().isNotEmpty) {
        _cachedToken = accessToken.trim();
        try {
          await GetStorage.init();
          await StorageController().saveLogin(_cachedToken!, email);
        } catch (_) {}
      }
    }

    return response;
  }

  // FETCH STUDENT PROFILE
  static Future<Response> fetchProfile() async {
    final token = _getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final response = await DioConnection.dio.post(
      "profile",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );

    return response;
  }

  // LOGOUT
  static Future<Response> logout() async {
    final token = _getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found.");
    }

    final response = await DioConnection.dio.post(
      "logout",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );

    _cachedToken = null;
    try {
      await StorageController().deleteToken();
    } catch (_) {}

    return response;
  }
// Change password
  static Future<Response> resetPassword(
    String oldpassword,
    String newpassword,
  ) async {
    final token = _getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final response = await DioConnection.dio.post(
      "change-password",
      queryParameters: {
        "old_password": oldpassword,
        "new_password": newpassword,
      },
      data: {
        "old_password": oldpassword,
        "new_password": newpassword,
      },
      options: Options(
        headers: {
          "Accept": "application/json",
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );
    return response;
  }
}
