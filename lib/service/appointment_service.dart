
import 'package:dio/dio.dart';

class AppointmentService {
  final Dio dio;

  AppointmentService({required this.dio});

  // Get bookable staff members.
  Future<Response> getStaff() {
    return dio.get('appointments/staff');
  }

  // Get availability for selected staff.
  Future<Response> getAvailability(int staffId) {
    return dio.get(
      'appointments/availability',
      queryParameters: {
        'staff_id': staffId,
      },
    );
  }

  // Create appointment request.
  Future<Response> bookAppointment({
    required int staffId,
    required String date,
    String? slotStart,
    required String purpose,
  }) {
    final Map<String, dynamic> requestData = {
      'staff_id': staffId,
      'date': date,
      'purpose': purpose,
    };

    // Add slot_start only when provided.
    if (slotStart != null && slotStart.isNotEmpty) {
      requestData['slot_start'] = slotStart;
    }

    return dio.post(
      'appointments',
      data: requestData,
    );
  }

  // Get all appointments.
  Future<Response> getMyAppointments() {
    return dio.get('appointments');
  }

  // Get appointment details.
  Future<Response> getAppointmentDetails(int id) {
    return dio.get('appointments/$id');
  }
}

// import 'package:dio/dio.dart';

// class AppointmentService {
//   final Dio dio;

//   AppointmentService({required this.dio});

//   Future<Response> getStaff() {
//     return dio.get('appointments/staff');
//   }

//   Future<Response> getAvailability(int staffId) {
//     return dio.get(
//       'appointments/availability',
//       queryParameters: {'staff_id': staffId},
//     );
//   }

//   Future<Response> bookAppointment({
//     required int staffId,
//     required String date,
//     required String slotStart,
//     required String purpose,
//   }) {
//     return dio.post(
//       'appointments',
//       data: {
//         'staff_id': staffId,
//         'date': date,
//         'slot_start': slotStart,
//         'purpose': purpose,
//       },
//     );
//   }

//   Future<Response> getMyAppointments() {
//     return dio.get('appointments');
//   }

//   Future<Response> getAppointmentDetails(int id) {
//     return dio.get('appointments/$id');
//   }
// }
