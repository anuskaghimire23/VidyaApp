import 'package:get/get.dart';
import 'package:vidya_app/model/message_model.dart';
import 'package:vidya_app/service/message_service.dart';
import 'package:vidya_app/view/message_detail_view.dart';

class MessageController extends GetxController {
  var messages = <Datum>[].obs;

  var isLoading = false.obs;
  var isDetailLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    getMessages();
  }

  // Fetch all messages
  Future<void> getMessages() async {
    try {
      isLoading.value = true;

      final response = await MessageService.getMessages();

      messages.value = response.data;

      print("TOTAL MESSAGES: ${messages.length}");
    } catch (e) {
      print("MESSAGE FETCH ERROR: $e");

      Get.snackbar(
        "Error",
        "Unable to load messages",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Open message details
  Future<void> openMessage(Datum message) async {
    try {
      isDetailLoading.value = true;

      if (message.id == null) {
        throw Exception("Message ID is missing");
      }

      final detail = await MessageService.getMessageById(message.id!);

      Get.to(() => MessageDetailView(message: detail));
    } catch (e) {
      print("MESSAGE DETAIL ERROR: $e");

      Get.snackbar(
        "Error",
        "Unable to open message",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isDetailLoading.value = false;
    }
  }

  // Format date: 26 JUN, 2026
  String formatDate(DateTime? date) {
    if (date == null) return "";

    const months = [
      "JAN",
      "FEB",
      "MAR",
      "APR",
      "MAY",
      "JUN",
      "JUL",
      "AUG",
      "SEP",
      "OCT",
      "NOV",
      "DEC",
    ];

    return "${date.day} ${months[date.month - 1]}, ${date.year}";
  }

  // Format time: 06:00 AM
  String formatTime(DateTime? date) {
    if (date == null) return "";

    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? "PM" : "AM";

    return "$hour:$minute $period";
  }
}
