
import 'package:get/get.dart';
import 'package:vidya_app/model/event_model.dart';
import 'package:vidya_app/service/event_service.dart';

class EventController extends GetxController {
  var events = <EventModel>[].obs;

  var isLoading = false.obs;
  var errorMessage = ''.obs;

  Future<void> fetchCalendar(DateTime month) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await EventService.fetchCalendar(
        month: month.month,
        year: month.year,
      );

      print('EVENT CALENDAR RESPONSE: ${response.data}');

      if (response.statusCode == 200) {
        final responseData = response.data;

        // API may return a direct list or a list inside "data".
        final List<dynamic> eventList =
            responseData is List
                ? responseData
                : (responseData['data'] ?? []);

        events.assignAll(
          eventList.map((item) {
            return EventModel.fromJson(
              Map<String, dynamic>.from(item),
            );
          }).toList(),
        );
      } else {
        errorMessage.value = 'Unable to load events';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print('EVENT ERROR: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Get events that fall on the selected calendar date.
  List<EventModel> eventsForDate(DateTime date) {
    return events.where((event) {
      if (event.opening == null) {
        return false;
      }

      final start = DateTime(
        event.opening!.year,
        event.opening!.month,
        event.opening!.day,
      );

      // If closing is null, treat it as a one-day event.
      final endDate = event.closing ?? event.opening!;

      final end = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
      );

      final selected = DateTime(date.year, date.month, date.day);

      return !selected.isBefore(start) && !selected.isAfter(end);
    }).toList();
  }
}
