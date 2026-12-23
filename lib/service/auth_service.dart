import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class AuthService {
  // Get saved authentication token
  static String? getAuthToken() {
    final box = GetStorage();
    final token = box.read<String>("token");

    if (token != null && token.trim().isNotEmpty) {
      return token.trim();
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
      // options: Options(
      //   headers: {
      //     "Accept": "application/json",
      //     "Content-Type": "application/json",
      //   },
      // ),
      options: Options(
  extra: {"skipAuth": true},
  headers: {
    "Accept": "application/json",
    "Content-Type": "application/json",
  },
),
    );

    return response;
  }

  // GET CURRENT LOGGED-IN USER
  // Used for identifying student/staff and permissions.
  static Future<Response> fetchCurrentUser() async {
    final token = getAuthToken();

    if (token == null) {
      throw Exception("Authentication token not found. Please login again.");
    }

    return await DioConnection.dio.get(
      "me",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  // FETCH PROFILE PAGE DATA
  // Keep this separate from /me.
  static Future<Response> fetchProfile() async {
    final token = getAuthToken();

    if (token == null) {
      throw Exception("Authentication token not found. Please login again.");
    }

    return await DioConnection.dio.post(
      "profile",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
// FETCH STAFF PROFILE
static Future<Response> fetchStaffProfile() async {
  final token = getAuthToken();

  if (token == null) {
    throw Exception("Authentication token not found. Please login again.");
  }

  return await DioConnection.dio.get(
    "web/profile",
    options: Options(
      headers: {
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      },
    ),
  );
}

// UPDATE STAFF PROFILE
static Future<Response> updateStaffProfile({
  required String firstName,
  required String lastName,
}) async {
  final token = getAuthToken();

  if (token == null) {
    throw Exception("Authentication token not found. Please login again.");
  }

  return await DioConnection.dio.patch(
    "web/profile",
    data: {
      "first_name": firstName,
      "last_name": lastName,
    },
    options: Options(
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    ),
  );
}

  // LOGOUT
  // Token deletion is handled by AuthController.
  static Future<Response> logout() async {
    final token = getAuthToken();

    if (token == null) {
      throw Exception("Authentication token not found.");
    }

    return await DioConnection.dio.post(
      "logout",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  // CHANGE PASSWORD
  static Future<Response> resetPassword(
    String oldpassword,
    String newpassword,
  ) async {
    final token = getAuthToken();

    if (token == null) {
      throw Exception("Authentication token not found. Please login again.");
    }

    return await DioConnection.dio.post(
      "change-password",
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
  }
}