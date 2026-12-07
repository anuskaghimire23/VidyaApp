
import 'package:dio/dio.dart';
import 'package:vidya_app/utils/dio_connector.dart';
import 'package:vidya_app/service/auth_service.dart';

class EventService {
  static Future<Response> fetchCalendar({
    required int month,
    required int year,
  }) async {
    final token = AuthService.getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found');
    }

    return await DioConnection.dio.post(
      'getCalendar',
      data: {
        'month': month,
        'year': year,
      },
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}
