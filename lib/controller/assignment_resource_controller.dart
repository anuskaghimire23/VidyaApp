

import 'package:get/get.dart';

import 'package:vidya_app/model/assignmnet_resource_model.dart';
import 'package:vidya_app/controller/academics_controller.dart';
import 'package:vidya_app/service/assignment_resource_service.dart';

class AssignmentResourceController extends GetxController {
  var resources = <AssignmentResourceModel>[].obs;

  Rxn<AssignmentResourceModel> selectedResource =
      Rxn<AssignmentResourceModel>();

  var isLoading = false.obs;
  var isDetailLoading = false.obs;

  var errorMessage = ''.obs;

  // Fetch resources from all subjects
  Future<void> fetchResourcesForAllSubjects({
    String type = 'Assignment',
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Get AcademicsController
      final academicsController = Get.find<AcademicsController>();

      // Always fetch the latest subjects from API
      await academicsController.fetchSubjects();

      // Get all subjects
      final subjects = academicsController.subjects;

      if (subjects.isEmpty) {
        resources.clear();
        errorMessage.value = 'No subjects available';
        return;
      }

      // Get all valid subject IDs dynamically
      final subjectIds = subjects
          .map((subject) => subject.id)
          .whereType<int>()
          .toSet()
          .toList();

      if (subjectIds.isEmpty) {
        resources.clear();
        errorMessage.value = 'No valid subject IDs found';
        return;
      }

      print('TOTAL SUBJECTS: ${subjectIds.length}');
      print('SUBJECT IDS: $subjectIds');

      // Fetch resources for all subjects simultaneously
      final responses = await Future.wait(
        subjectIds.map((subjectId) async {
          try {
            final response =
                await AssignmentResourceService.fetchResources(
              subjectId: subjectId,
              type: type,
            );

            print('RESOURCE SUBJECT $subjectId: ${response.data}');

            if (response.statusCode == 200) {
              final body = response.data;

              final List<dynamic> list = body is List
                  ? body
                  : body is Map
                      ? (body['data'] is List
                          ? body['data']
                          : [])
                      : [];

              return list
                  .whereType<Map>()
                  .map(
                    (item) => AssignmentResourceModel.fromJson(
                      Map<String, dynamic>.from(item),
                    ),
                  )
                  .toList();
            }

            return <AssignmentResourceModel>[];
          } catch (e) {
            print('ERROR FETCHING SUBJECT $subjectId: $e');
            return <AssignmentResourceModel>[];
          }
        }),
      );

      // Combine resources from all subjects
      final allResources = responses
          .expand((resourceList) => resourceList)
          .toList();

      // Remove duplicate resources using resource ID
      final uniqueResources = <int, AssignmentResourceModel>{};

      for (final resource in allResources) {
        final resourceId = resource.id;
        if (resourceId != null) {
          uniqueResources[resourceId] = resource;
        }
      }

      // Update observable list
      resources.assignAll(uniqueResources.values.toList());

      print('TOTAL RESOURCES: ${resources.length}');

      if (resources.isEmpty) {
        errorMessage.value = 'No resources available';
      }
    } catch (e) {
      print('RESOURCE ERROR: $e');
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch resource details by ID
  Future<void> fetchResourceById(int id) async {
    try {
      isDetailLoading.value = true;
      selectedResource.value = null;
      errorMessage.value = '';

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
