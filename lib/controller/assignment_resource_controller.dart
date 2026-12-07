
import 'package:get/get.dart';

import 'package:vidya_app/model/assignmnet_resource_model.dart';
import 'package:vidya_app/service/assignment_resource_service.dart';

class AssignmentResourceController extends GetxController {

  var resources = <AssignmentResourceModel>[].obs;

  Rxn<AssignmentResourceModel> selectedResource =
      Rxn<AssignmentResourceModel>();

  var isLoading = false.obs;
  var isDetailLoading = false.obs;

  var errorMessage = ''.obs;

  // Fetch all resources
  Future<void> fetchResources({
    required int subjectId,
    String type = 'Assignment',
  }) async {

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response =
          await AssignmentResourceService.fetchResources(
        subjectId: subjectId,
        type: type,
      );

      print('RESOURCE RESPONSE: ${response.data}');

      if (response.statusCode == 200) {

        final data = response.data;

        final List<dynamic> list = data is List
            ? data
            : (data['data'] ?? []);

        resources.assignAll(
          list.map(
            (item) => AssignmentResourceModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          ).toList(),
        );

      } else {
        errorMessage.value = 'Unable to load resources';
      }

    } catch (e) {
      errorMessage.value = e.toString();
      print('RESOURCE ERROR: $e');

    } finally {
      isLoading.value = false;
    }
  }

  // Fetch resource details
  Future<void> fetchResourceById(int id) async {

    try {
      isDetailLoading.value = true;
      selectedResource.value = null;

      final response =
          await AssignmentResourceService.fetchResourceById(id);

      print('RESOURCE DETAIL: ${response.data}');

      if (response.statusCode == 200) {

        final data = response.data;

        final Map<String, dynamic> json =
            Map<String, dynamic>.from(
          data is Map && data['data'] is Map
              ? data['data']
              : data,
        );

        selectedResource.value =
            AssignmentResourceModel.fromJson(json);
      }

    } catch (e) {
      print('RESOURCE DETAIL ERROR: $e');
      errorMessage.value = e.toString();

    } finally {
      isDetailLoading.value = false;
    }
  }
}
