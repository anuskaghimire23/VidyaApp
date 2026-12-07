import 'package:dio/dio.dart';
import 'package:vidya_app/service/auth_service.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class AcadaemicService {
  static Future<Response> fetchSubjects() async {
    final token = AuthService.getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    return await DioConnection.dio.post(
      "subject",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );
  }

  static Future<Response> fetchAttendance({
    required int month,
    required int year,
  }) async {
    final token = AuthService.getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final payload = {
      "month": month,
      "year": year,
    };

    final options = Options(
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    return await DioConnection.dio.post(
      "getMyAttendance",
      data: payload,
      queryParameters: payload,
      options: options,
    );
  }

   // Fetch assignments
  static Future<Response> fetchAssignments() async {
    final token = AuthService.getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    return await DioConnection.dio.post(
      "assignment",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}