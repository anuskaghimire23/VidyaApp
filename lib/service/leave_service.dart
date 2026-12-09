import 'package:vidya_app/utils/dio_connector.dart';

class LeaveService {

  // Get all leave requests
  static Future<List<dynamic>> getLeaveRequests() async {
    final response = await DioConnection.dio.post('leave_request');

    // print("LEAVE API RESPONSE: ${response.data}");

    return List<dynamic>.from(response.data);
  }

  // Submit a new leave request
  static Future<void> addLeaveRequest({
    required String subject,
    required String reason,
    required String dateFrom,
    required String dateTo,
  }) async {
    final response = await DioConnection.dio.post(
      'add_leave_request',
      data: {
        "subject": subject,
        "reason": reason,
        "date_from": dateFrom,
        "date_to": dateTo,
      },
    );

    print("ADD LEAVE RESPONSE: ${response.data}");
  }
}