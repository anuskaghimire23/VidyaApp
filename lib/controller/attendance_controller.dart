import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import 'package:vidya_app/model/academics_model/attendance_model.dart';
import 'package:vidya_app/service/academics_service.dart';
import 'package:vidya_app/service/auth_service.dart';

class AttendanceController extends GetxController {
  var attendanceList = <AttendanceModel>[].obs;
  var isLoading = false.obs;
  var errorMessage = ''.obs;

  /// 0 = Monthly, 1 = Yearly
  var selectedTab = 1.obs;
  var selectedMonthIndex = 0.obs;
  var selectedYear = DateTime.now().year.obs;

  @override
  void onInit() {
    super.onInit();
    if (AuthService.getAuthToken() != null) {
      fetchAttendance();
    }
  }

  void selectTab(int index) {
    selectedTab.value = index;
  }

  void selectMonth(int index) {
    if (index >= 0 && index < attendanceList.length) {
      selectedMonthIndex.value = index;
    }
  }

  List<AttendanceModel> _parseAttendancePayload(
    dynamic body, {
    int? fallbackMonth,
    int? fallbackYear,
  }) {
    final List<AttendanceModel> parsed = [];
    dynamic rawList;

    if (body is List) {
      rawList = body;
    } else if (body is Map) {
      final mapBody = Map<String, dynamic>.from(body);
      if (mapBody.containsKey('total_present') ||
          mapBody.containsKey('total_absent') ||
          mapBody.containsKey('total_days')) {
        mapBody['month'] ??= fallbackMonth;
        mapBody['year'] ??= fallbackYear;
        parsed.add(AttendanceModel.fromJson(mapBody));
      } else {
        final direct = mapBody['data'] ??
            mapBody['attendance'] ??
            mapBody['attendances'] ??
            mapBody['records'];
        if (direct is List) {
          rawList = direct;
        } else if (direct is Map) {
          final nestedMap = Map<String, dynamic>.from(direct);
          if (nestedMap.containsKey('total_present') ||
              nestedMap.containsKey('total_absent') ||
              nestedMap.containsKey('total_days')) {
            nestedMap['month'] ??= fallbackMonth;
            nestedMap['year'] ??= fallbackYear;
            parsed.add(AttendanceModel.fromJson(nestedMap));
          } else {
            rawList = nestedMap['data'] ??
                nestedMap['attendance'] ??
                nestedMap['attendances'] ??
                nestedMap['records'];
          }
        }
      }
    }

    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map) {
          final itemMap = Map<String, dynamic>.from(item);
          itemMap['month'] ??= fallbackMonth;
          itemMap['year'] ??= fallbackYear;
          parsed.add(AttendanceModel.fromJson(itemMap));
        }
      }
    }

    return parsed;
  }

  String _extractDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final msg = data['message'] ?? data['error'];
      if (msg != null && msg.toString().trim().isNotEmpty) {
        return msg.toString().trim();
      }
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> fetchAttendance() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final year = selectedYear.value;
      final List<AttendanceModel> collected = [];
      Object? firstError;

      final responses = await Future.wait(
        List.generate(12, (index) async {
          final month = index + 1;
          try {
            final response = await AcadaemicService.fetchAttendance(
              month: month,
              year: year,
            );
            return (month: month, response: response, error: null as Object?);
          } catch (e) {
            return (month: month, response: null as Response?, error: e);
          }
        }),
      );

      for (final entry in responses) {
        if (entry.error != null) {
          firstError ??= entry.error;
          continue;
        }
        final response = entry.response;
        if (response != null && response.statusCode == 200) {
          collected.addAll(
            _parseAttendancePayload(
              response.data,
              fallbackMonth: entry.month,
              fallbackYear: year,
            ),
          );
        }
      }

      if (collected.isEmpty && firstError != null) {
        final err = firstError;
        if (err is DioException) {
          errorMessage.value = _extractDioError(err);
        } else if (err.toString().contains('Authentication token')) {
          errorMessage.value = err.toString().replaceFirst('Exception: ', '');
        } else {
          errorMessage.value = 'Something went wrong. Please try again.';
        }
        return;
      }

      collected.sort((a, b) => (a.month ?? 0).compareTo(b.month ?? 0));
      attendanceList.value = collected;

      if (attendanceList.isNotEmpty) {
        final currentMonth = DateTime.now().month;
        final currentIdx = attendanceList.indexWhere(
          (item) => item.month == currentMonth,
        );
        selectedMonthIndex.value =
            currentIdx >= 0 ? currentIdx : attendanceList.length - 1;
      } else {
        selectedMonthIndex.value = 0;
      }
    } on DioException catch (e) {
      errorMessage.value = _extractDioError(e);
    } catch (e) {
      errorMessage.value = e.toString().contains('Authentication token')
          ? e.toString().replaceFirst('Exception: ', '')
          : 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  int get totalPresentYearly => attendanceList.fold<int>(
        0,
        (sum, item) => sum + (item.totalPresent ?? 0),
      );

  int get totalAbsentYearly => attendanceList.fold<int>(
        0,
        (sum, item) => sum + (item.totalAbsent ?? 0),
      );

  int get totalDaysYearly => attendanceList.fold<int>(
        0,
        (sum, item) => sum + (item.totalDays ?? 0),
      );

  int get totalLeaveYearly => attendanceList.fold<int>(
        0,
        (sum, item) => sum + (item.totalLeave ?? 0),
      );

  int get totalHolidaysYearly => attendanceList.fold<int>(
        0,
        (sum, item) => sum + (item.totalHolidays ?? 0),
      );

  AttendanceModel? get selectedMonthRecord {
    if (attendanceList.isEmpty) return null;
    final idx = selectedMonthIndex.value.clamp(0, attendanceList.length - 1);
    return attendanceList[idx];
  }

  int get activePresent => selectedTab.value == 1
      ? totalPresentYearly
      : (selectedMonthRecord?.totalPresent ?? 0);

  int get activeAbsent => selectedTab.value == 1
      ? totalAbsentYearly
      : (selectedMonthRecord?.totalAbsent ?? 0);

  int get activeTotalDays {
    final days = selectedTab.value == 1
        ? totalDaysYearly
        : (selectedMonthRecord?.totalDays ?? 0);
    if (days > 0) return days;
    return activePresent + activeAbsent;
  }

  double get activePresentRatio {
    final total = activePresent + activeAbsent;
    if (total <= 0) return 0;
    return (activePresent / total).clamp(0.0, 1.0);
  }

  double get activeAttendancePercent {
    final total = activePresent + activeAbsent;
    if (total <= 0) return 0;
    return (activePresent / total) * 100;
  }

  double percentForRecord(AttendanceModel item) {
    final present = item.totalPresent ?? 0;
    final absent = item.totalAbsent ?? 0;
    final total = (item.totalDays != null && item.totalDays! > 0)
        ? item.totalDays!
        : (present + absent);
    if (total <= 0) return 0;
    return (present / total) * 100;
  }

  double get yearlyOverallPercent {
    final total = totalDaysYearly > 0
        ? totalDaysYearly
        : (totalPresentYearly + totalAbsentYearly);
    if (total <= 0) return 0;
    return (totalPresentYearly / total) * 100;
  }
}
