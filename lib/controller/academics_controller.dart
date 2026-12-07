import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/academics_model/subject_model.dart';
import 'package:vidya_app/service/academics_service.dart';
import 'package:vidya_app/service/auth_service.dart';

class AcademicsController extends GetxController {
  var subjects = <SubjectModel>[].obs;

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    if (AuthService.getAuthToken() != null) {
      fetchSubjects();
    }
  }

  Future<void> fetchSubjects() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await AcadaemicService.fetchSubjects();

      if (response.statusCode == 200) {
        final body = response.data;

        // Supports a direct list, {"data": [...]}, {"subjects": [...]}, or nested maps.
        dynamic subjectList;
        if (body is List) {
          subjectList = body;
        } else if (body is Map) {
          final direct = body['data'] ?? body['subjects'] ?? body['subject'];
          if (direct is List) {
            subjectList = direct;
          } else if (direct is Map) {
            subjectList =
                direct['data'] ?? direct['subjects'] ?? direct['subject'];
          }
        }

        if (subjectList is List) {
          subjects.value = subjectList
              .whereType<Map>()
              .map((item) => SubjectModel.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .toList();
        } else {
          subjects.clear();
          errorMessage.value = 'Invalid subject response from server';
        }
      } else {
        errorMessage.value = 'Unable to fetch subjects';
      }
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is Map) {
        final msg = data['message'] ?? data['error'];
        if (msg != null && msg.toString().trim().isNotEmpty) {
          errorMessage.value = msg.toString().trim();
          return;
        }
      }
      errorMessage.value = 'Something went wrong. Please try again.';
    } catch (e) {
      errorMessage.value = e.toString().contains('Authentication token')
          ? e.toString().replaceFirst('Exception: ', '')
          : 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}