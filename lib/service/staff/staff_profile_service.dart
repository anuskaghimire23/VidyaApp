import 'package:dio/dio.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class StaffProfileService {
  static Future<Response> getStaffProfile() async {
    return await DioConnection.dio.get(
      "web/profile",
    );
  }
}