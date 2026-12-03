
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class LeaveRequestController extends GetxController {

//   var subject = TextEditingController();
//   var reason = TextEditingController();

//   var fromDate = DateTime.now().obs;
//   var toDate = DateTime.now().add(Duration(days: 1)).obs;

//   void updateFromDate(DateTime date) {
//     fromDate.value = date;
//   }

//   void updateToDate(DateTime date) {
//     toDate.value = date;
//   }

//   String formatDate(DateTime date) {
//     return "${_month(date.month)} ${date.day}, ${date.year}";
//   }

//   String _month(int month) {
//     List<String> months = [
//       "January", "February", "March", "April",
//       "May", "June", "July", "August",
//       "September", "October", "November", "December"
//     ];

//     return months[month - 1];
//   }

//   @override
//   void onClose() {
//     subject.dispose();
//     reason.dispose();
//     super.onClose();
//   }
// }



import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/leve_reuqest_model.dart';


class LeaveRequestController extends GetxController {

  var subject = TextEditingController();
  var reason = TextEditingController();

  var fromDate = DateTime.now().obs;
  var toDate = DateTime.now().add(Duration(days: 1)).obs;

  // Leave Request List
  var leaveRequests = <LeaveRequestModel>[].obs;

  // Add Leave Request
  void addRequest() {

    leaveRequests.add(
      LeaveRequestModel(
        subject: subject.text,
        reason: reason.text,
        fromDate: fromDate.value,
        toDate: toDate.value,
      ),
    );

    subject.clear();
    reason.clear();

    fromDate.value = DateTime.now();
    toDate.value = DateTime.now().add(Duration(days: 1));

  }

  void updateFromDate(DateTime date) {
    fromDate.value = date;
  }

  void updateToDate(DateTime date) {
    toDate.value = date;
  }

  String formatDate(DateTime date) {
    return "${_month(date.month)} ${date.day}, ${date.year}";
  }

  String _month(int month) {
    List<String> months = [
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

