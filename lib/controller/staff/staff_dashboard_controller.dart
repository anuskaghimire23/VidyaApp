import 'package:get/get.dart';
import 'package:vidya_app/model/staff_model/staff_dashboard_model.dart';
import 'package:vidya_app/service/staff/staff_dashboard_service.dart';

class StaffDashboardController extends GetxController {
  Rxn<StaffDashboardModel> dashboard =
      Rxn<StaffDashboardModel>();

  var isLoading = false.obs;
  var errorMessage = "".obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    try {
      isLoading.value = true;
      errorMessage.value = "";

      final response =
          await StaffDashboardService.getDashboard();

      if (response.statusCode == 200 && response.data is Map) {
        dashboard.value = StaffDashboardModel.fromJson(
          Map<String, dynamic>.from(response.data),
        );

        if (dashboard.value?.success != true) {
          errorMessage.value = "Unable to load dashboard.";
        }
      } else {
        errorMessage.value = "Unable to load dashboard.";
      }
    } catch (e) {
      print("STAFF DASHBOARD ERROR: $e");
      errorMessage.value = "Something went wrong. Please try again.";
    } finally {
      isLoading.value = false;
    }
  }
}