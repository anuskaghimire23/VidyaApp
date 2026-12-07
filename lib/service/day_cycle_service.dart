
import 'package:dio/dio.dart';
import 'package:vidya_app/service/auth_service.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class DayCycleService {
  static Future<Response> fetchDayCycle() async {
    final token = AuthService.getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    return await DioConnection.dio.post(
      "myDayCycle",
      options: Options(
        headers: {
          "Accept": "application/json",
          "Authorization": "Bearer $token",
        },
      ),
    );
  }
}
