import 'package:dio/dio.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class StaffDashboardService {
  static Future<Response> getDashboard() async {
    return await DioConnection.dio.get(
      "web/dashboard",
    );
  }
}