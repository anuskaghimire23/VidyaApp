
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/academics_model/assignmnet_model.dart';
import 'package:vidya_app/service/academics_service.dart';


class AssignmentController extends GetxController {
  var assignments = <AssignmentModel>[].obs;

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  var selectedSubject = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAssignments();
  }

  // Get unique subject names for horizontal filter
  List<String> get subjectNames {
    final names = assignments
        .map((assignment) => assignment.subject?.name)
        .where((name) => name != null && name.trim().isNotEmpty)
        .map((name) => name!.trim())
        .toSet()
        .toList();

    return ['All', ...names];
  }

  // Filter assignments according to selected subject
  List<AssignmentModel> get filteredAssignments {
    if (selectedSubject.value == 'All') {
      return assignments;
    }

    return assignments.where((assignment) {
      return assignment.subject?.name == selectedSubject.value;
    }).toList();
  }

  void selectSubject(String subject) {
    selectedSubject.value = subject;
  }

  Future<void> fetchAssignments() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await AcadaemicService.fetchAssignments();

      // print('Assignment Status: ${response.statusCode}');
      // print('Assignment Response: ${response.data}');

      if (response.statusCode == 200) {
        final body = response.data;

        dynamic assignmentList;

        if (body is List) {
          assignmentList = body;
        } else if (body is Map) {
          assignmentList = body['data'] ??
              body['assignments'] ??
              body['results'];
        }

        if (assignmentList is List) {
          assignments.value = assignmentList.map((item) {
            return AssignmentModel.fromJson(
              Map<String, dynamic>.from(item),
            );
          }).toList();

          // Reset filter if selected subject is no longer available
          if (!subjectNames.contains(selectedSubject.value)) {
            selectedSubject.value = 'All';
          }
        } else {
          assignments.clear();
          errorMessage.value = 'Invalid assignment response from server';
        }
      } else {
        errorMessage.value = 'Unable to fetch assignments';
      }
    } on DioException catch (e) {
      print('========== ASSIGNMENT API ERROR ==========');
      print('URL: ${e.requestOptions.uri}');
      print('Status: ${e.response?.statusCode}');
      print('Response: ${e.response?.data}');
      print('Message: ${e.message}');
      print('==========================================');

      errorMessage.value = 'Something went wrong. Please try again.';
    } catch (e) {
      print('Assignment Error: $e');
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  // Determine status using due date
  String assignmentStatus(AssignmentModel assignment) {
    final dueDate = assignment.duedate;

    if (dueDate == null) {
      return 'Pending';
    }

    final today = DateTime.now();

    final due = DateTime(
      dueDate.year,
      dueDate.month,
      dueDate.day,
    );

    final current = DateTime(
      today.year,
      today.month,
      today.day,
    );

    return due.isBefore(current) ? 'Overdue' : 'Pending';
  }
}
