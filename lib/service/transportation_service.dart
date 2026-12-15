import 'package:dio/dio.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class TransportationService {

  // GET TRANSPORT STAFF
  Future<dynamic> getTransportStaff() async {
    return await _post('myTransportStaff');
  }

  // GET BUS ROUTE
  Future<dynamic> getBusRoute() async {
    return await _post('myBusRoute');
  }

  // COMMON POST METHOD
  Future<dynamic> _post(String endpoint) async {
    try {
      final response =
          await DioConnection.dio.post(endpoint);

      return response.data;

    } on DioException catch (e) {

      final data = e.response?.data;

      // CHECK EXACT BACKEND MESSAGE
      if (data is Map) {
        final message =
            data['message']?.toString().trim().toLowerCase() ?? '';

        if (message == 'bus is not assigned') {
          return data;
        }
      }

      // OTHER ERRORS GO TO CONTROLLER
      rethrow;
    }
  }
}