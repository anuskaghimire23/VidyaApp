import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:vidya_app/model/day-cycle_model.dart';
import 'package:vidya_app/service/day_cycle_service.dart';

class DashboardController extends GetxController {
  Rxn<DayCycleModel> dayCycle = Rxn<DayCycleModel>();
  var isDayCycleLoading = false.obs;
  var dayCycleError = ''.obs;
  var educationExpanded = true.obs;

  var selectedIndex = 0.obs;

  void toggleEducation() {
    educationExpanded.value = !educationExpanded.value;
  }

  void changeIndex(int index) {
    selectedIndex.value = index;
  }

  Future<void> fetchDayCycle() async {
  try {
    isDayCycleLoading.value = true;

    final response = await DayCycleService.fetchDayCycle();

    print("DAY CYCLE STATUS: ${response.statusCode}");
    print("DAY CYCLE RESPONSE: ${response.data}");

    if (response.statusCode == 200) {
      final data = response.data;

      dayCycle.value = DayCycleModel.fromJson(
        Map<String, dynamic>.from(
          data is Map && data['data'] is Map
              ? data['data']
              : data,
        ),
      );

      // print("CYCLE COUNT: ${dayCycle.value?.cycleCount}");
      // print("DAY COUNT: ${dayCycle.value?.dayCount}");
    }
  } catch (e) {
    print("DAY CYCLE ERROR: $e");
  } finally {
    isDayCycleLoading.value = false;
  }
}

  @override
  void onInit() {
    super.onInit();
    fetchDayCycle();
  }
}
