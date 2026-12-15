
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import 'package:vidya_app/model/appointment/staff_model.dart' as staff;
import 'package:vidya_app/model/appointment/appointment_request_model.dart';
import 'package:vidya_app/model/appointment/appointment_availability_model.dart';
import 'package:vidya_app/model/appointment/my_appointments_model.dart'
    as appointment_list;

import 'package:vidya_app/service/appointment_service.dart';

class AppointmentController extends GetxController {
  final AppointmentService service;

  AppointmentController({required this.service});

  // Staff
  final staffList = <staff.Datum>[].obs;

  // Availability
  final availability = Rxn<AppointmentAvailabilityModel>();

  // Appointments
  final myAppointments = <dynamic>[].obs;
  final selectedAppointment = Rxn<dynamic>();

  // Loading states
  final isLoading = false.obs;
  final isAvailabilityLoading = false.obs;
  final isBooking = false.obs;

  // Selected values
  final selectedStaff = Rxn<staff.Datum>();
  final selectedDate = ''.obs;
  final selectedSlot = ''.obs;
  final purposeController = ''.obs;

  // Check whether selected staff requires a time slot.
  bool get needsSlot {
    return availability.value?.data?.needsSlot ??
        selectedStaff.value?.needsSlot ??
        false;
  }

  // Show today and the next 9 days only.
  // List<Day> get availableDays {
  //   final today = DateUtils.dateOnly(DateTime.now());
  //   final lastDate = today.add(const Duration(days: 9));

  //   final days = availability.value?.data?.days ?? [];

  //   return days.where((day) {
  //     if (day.date == null) return false;

  //     final date = DateUtils.dateOnly(day.date!);

  //     return !date.isBefore(today) && !date.isAfter(lastDate);
  //   }).toList();
  // }// Show backend available dates from today to the next 9 days.
List<Day> get availableDays {
  final today = DateUtils.dateOnly(DateTime.now());
  final lastDate = today.add(const Duration(days: 9));

  final days = availability.value?.data?.days ?? [];

  return days.where((day) {
    if (day.date == null) return false;

    final date = DateUtils.dateOnly(day.date!.toLocal());

    return !date.isBefore(today) && !date.isAfter(lastDate);
  }).toList();
}

  // Format date as yyyy-MM-dd.
  String _formatDate(DateTime date) {
    final localDate = date.toLocal();

    return '${localDate.year}-'
        '${localDate.month.toString().padLeft(2, '0')}-'
        '${localDate.day.toString().padLeft(2, '0')}';
  }

  // Get selected day from backend availability.
  Day? get selectedDay {
    for (final day in availableDays) {
      if (day.date != null &&
          _formatDate(day.date!) == selectedDate.value) {
        return day;
      }
    }

    return null;
  }

  // Get available time slots for selected date.
  List<Slot> get availableSlots {
    if (!needsSlot) return [];

    return selectedDay?.slots
            .where((slot) => slot.available == true)
            .toList() ??
        [];
  }

  // Check whether a date can be selected.
  bool isDaySelectable(Day day) {
    if (day.available != true || day.date == null) {
      return false;
    }

    if (!needsSlot) {
      return true;
    }

    return day.slots.any((slot) => slot.available == true);
  }

  // Fetch staff list.
  Future<void> fetchStaff() async {
    try {
      isLoading.value = true;

      final response = await service.getStaff();

      final model = staff.StaffModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      staffList.assignAll(model.data);
    } on DioException catch (e) {
      _handleError('Unable to load staff', e);
    } catch (e) {
      Get.snackbar('Error', 'Unable to load staff: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Select staff and fetch availability.
  Future<void> selectStaff(staff.Datum selected) async {
    selectedStaff.value = selected;

    selectedDate.value = '';
    selectedSlot.value = '';
    purposeController.value = '';

    availability.value = null;

    if (selected.id == null) return;

    await fetchAvailability(selected.id!);
  }

  // Fetch staff availability.
  Future<void> fetchAvailability(int staffId) async {
    try {
      isAvailabilityLoading.value = true;

      final response = await service.getAvailability(staffId);

      final model = AppointmentAvailabilityModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      availability.value = model;

      selectedDate.value = '';
      selectedSlot.value = '';

      if (model.data == null) {
        Get.snackbar(
          'Error',
          'Availability information is unavailable.',
        );
      }
    } on DioException catch (e) {
      availability.value = null;
      _handleError('Unable to load availability', e);
    } catch (e) {
      availability.value = null;
      Get.snackbar('Error', 'Unable to load availability: $e');
    } finally {
      isAvailabilityLoading.value = false;
    }
  }

  // Select appointment date.
  void selectDate(String date) {
    selectedDate.value = date;
    selectedSlot.value = '';
  }

  // Select appointment time slot.
  void selectSlot(String slot) {
    if (!needsSlot) return;

    final isAvailable = availableSlots.any(
      (item) => item.start == slot,
    );

    if (!isAvailable) return;

    selectedSlot.value = slot;
  }

  // Submit appointment request.
  Future<void> bookAppointment() async {
    final currentStaff = selectedStaff.value;

    if (currentStaff?.id == null) {
      Get.snackbar('Required', 'Please select staff.');
      return;
    }

    if (selectedDate.value.isEmpty) {
      Get.snackbar('Required', 'Please select an appointment date.');
      return;
    }

    if (purposeController.value.trim().isEmpty) {
      Get.snackbar('Required', 'Please enter appointment purpose.');
      return;
    }

    final day = selectedDay;

    if (day == null || !isDaySelectable(day)) {
      Get.snackbar('Unavailable', 'Please select an available date.');
      return;
    }

    String? slotStart;

    if (needsSlot) {
      if (selectedSlot.value.isEmpty) {
        Get.snackbar('Required', 'Please select a time slot.');
        return;
      }

      Slot? selectedAvailableSlot;

      for (final slot in availableSlots) {
        if (slot.start == selectedSlot.value) {
          selectedAvailableSlot = slot;
          break;
        }
      }

      if (selectedAvailableSlot == null) {
        Get.snackbar(
          'Unavailable',
          'Please select another available time slot.',
        );
        return;
      }

      slotStart = selectedAvailableSlot.start;
    }

    try {
      // isBooking.value = true;

      // final response = await service.bookAppointment(
      //   staffId: currentStaff!.id!,
      //   date: selectedDate.value,
      //   slotStart: slotStart,
      //   purpose: purposeController.value.trim(),
      // );

      // AppointmentRequestModel.fromJson(
      //   Map<String, dynamic>.from(response.data),
      // );

      // await fetchMyAppointments();

      // Get.back();

      // Get.snackbar(
      //   'Success',
      //   'Appointment request submitted successfully.',
      //   backgroundColor: Colors.black,
      //   colorText: Colors.white,
      //   snackPosition: SnackPosition.BOTTOM,
      //   duration: const Duration(seconds: 3),
      //   margin: const EdgeInsets.all(12),
      //   borderRadius: 10,
      // );
      final response = await service.bookAppointment(
  staffId: currentStaff!.id!,
  date: selectedDate.value,
  slotStart: slotStart,
  purpose: purposeController.value.trim(),
);

final result = AppointmentRequestModel.fromJson(
  Map<String, dynamic>.from(response.data),
);

if (result.success == true) {
  await fetchMyAppointments();

  Get.back();

  Get.snackbar(
    'Success',
    'Appointment request submitted successfully!',
    backgroundColor: Colors.green,
    colorText: Colors.white,
    snackPosition: SnackPosition.BOTTOM,
    duration: const Duration(seconds: 3),
    margin: const EdgeInsets.all(12),
    borderRadius: 10,
  );
} else {
  Get.snackbar(
    'Failed',
    'Unable to submit appointment request.',
    snackPosition: SnackPosition.BOTTOM,
  );
}
    } on DioException catch (e) {
      _handleError('Booking Failed', e);
    } catch (e) {
      Get.snackbar('Booking Failed', e.toString());
    } finally {
      isBooking.value = false;
    }
  }

  // Display backend error message.
  void _handleError(String title, DioException e) {
    final responseData = e.response?.data;

    String errorMessage = 'Something went wrong.';

    if (responseData is Map) {
      errorMessage = responseData['message']?.toString() ?? errorMessage;

      final errors = responseData['errors'];

      if (errors is Map) {
        final details = errors.entries.map((entry) {
          final value = entry.value;

          if (value is List) {
            return '${entry.key}: ${value.join(', ')}';
          }

          return '${entry.key}: $value';
        }).join('\n');

        if (details.isNotEmpty) {
          errorMessage += '\n$details';
        }
      }
    } else if (responseData != null) {
      errorMessage = responseData.toString();
    }

    Get.snackbar(
      title,
      errorMessage,
      duration: const Duration(seconds: 6),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Fetch all appointments.
  Future<void> fetchMyAppointments() async {
    try {
      isLoading.value = true;

      final response = await service.getMyAppointments();

      final model = appointment_list.MyAppointmentsModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      myAppointments.assignAll(model.data);
    } on DioException catch (e) {
      _handleError('Unable to load appointments', e);
    } catch (e) {
      Get.snackbar('Error', 'Unable to load appointments: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch appointment details.
  Future<void> fetchAppointmentDetails(int id) async {
    try {
      isLoading.value = true;

      final response = await service.getAppointmentDetails(id);

      final model = AppointmentRequestModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      selectedAppointment.value = model.data;
    } on DioException catch (e) {
      _handleError('Unable to load appointment details', e);
    } catch (e) {
      Get.snackbar('Error', 'Unable to load appointment details: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
