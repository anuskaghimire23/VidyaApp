
import 'package:dio/dio.dart';
import 'package:vidya_app/utils/dio_connector.dart';
import 'package:vidya_app/service/auth_service.dart';

class TransportationService {
  static Future<Response> getTransportStaff() async {
    final token = await AuthService.getAuthToken();

    return await DioConnection.dio.post(
      'myTransportStaff',
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },

        // Accept 404 because the API uses it
        // when a student has no bus assignment.
        validateStatus: (status) {
          return status != null &&
              ((status >= 200 && status < 300) || status == 404);
        },
      ),
    );
  }

  static Future<Response> getBusRoute() async {
    final token = await AuthService.getAuthToken();

    return await DioConnection.dio.post(
      'myBusRoute',
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },

        validateStatus: (status) {
          return status != null &&
              ((status >= 200 && status < 300) || status == 404);
        },
      ),
    );
  }
}
