
import 'package:dio/dio.dart';
import 'package:vidya_app/utils/dio_connector.dart';
import 'package:vidya_app/service/auth_service.dart';

class AssignmentResourceService {

  // Fetch resources by subject ID and type
  static Future<Response> fetchResources({
    required int subjectId,
    required String type,
  }) async {

    final token = AuthService.getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found');
    }

    return await DioConnection.dio.post(
      'assignmentresource',
      data: {
        'subject_id': subjectId,
        'type': type,
      },
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }

  // Fetch one resource by ID
  static Future<Response> fetchResourceById(int id) async {

    final token = AuthService.getAuthToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token not found');
    }

    return await DioConnection.dio.get(
      'assignmentresourceById/$id',
      options: Options(
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ),
    );
  }
}
