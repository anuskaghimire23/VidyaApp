
import 'package:get/get.dart';

class DashboardController extends GetxController {

  var educationExpanded = true.obs;

  var selectedIndex = 0.obs;

  void toggleEducation() {
    educationExpanded.value = !educationExpanded.value;
  }

  void changeIndex(int index) {
    selectedIndex.value = index;
  }

}
