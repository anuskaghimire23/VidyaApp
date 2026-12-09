import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/leave_model.dart';
import 'package:vidya_app/service/leave_service.dart';


class LeaveRequestController extends GetxController {
  
  final subject = TextEditingController();
  final reason = TextEditingController();

  var fromDate = DateTime.now().obs;
  var toDate = DateTime.now().add(const Duration(days: 1)).obs;

  var leaveRequests = <LeaveModel>[].obs;

  var isLoading = false.obs;
  var isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    getLeaveRequests();
  }

  // Fetch leave requests from backend
  Future<void> getLeaveRequests() async {
  try {
    isLoading.value = true;

    final response = await LeaveService.getLeaveRequests();

    leaveRequests.value = response.map((item) {
      return LeaveModel.fromJson(
        Map<String, dynamic>.from(item),
      );
    }).toList();

    // print("TOTAL LEAVE REQUESTS: ${leaveRequests.length}");

  } catch (e) {
    print("LEAVE FETCH ERROR: $e");
  } finally {
    isLoading.value = false;
  }
}
  // Submit leave request to backend
  Future<void> addRequest() async {
    try {
      isSubmitting.value = true;

      await LeaveService.addLeaveRequest(
        subject: subject.text.trim(),
        reason: reason.text.trim(),
        dateFrom: formatApiDate(fromDate.value),
        dateTo: formatApiDate(toDate.value),
      );

      subject.clear();
      reason.clear();

      fromDate.value = DateTime.now();
      toDate.value = DateTime.now().add(const Duration(days: 1));

      await getLeaveRequests();

      Get.back();

      Get.snackbar(
        "Success",
        "Leave request submitted successfully",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      print("LEAVE SUBMIT ERROR: $e");

      Get.snackbar(
        "Error",
        "Unable to submit leave request",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void updateFromDate(DateTime date) {
    fromDate.value = date;
  }

  void updateToDate(DateTime date) {
    toDate.value = date;
  }

  // Format date for displaying in UI
  String formatDate(DateTime? date) {
    if (date == null) return "";

    return "${_month(date.month)} ${date.day}, ${date.year}";
  }

  // Format date for backend: yyyy-MM-dd
  String formatApiDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  String _month(int month) {
    const months = [
      "January", "February", "March", "April",
      "May", "June", "July", "August",
      "September", "October", "November", "December"
    ];

    return months[month - 1];
  }

  @override
  void onClose() {
    subject.dispose();
    reason.dispose();
    super.onClose();
  }
}