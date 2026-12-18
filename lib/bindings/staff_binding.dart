import 'package:get/get.dart';
import 'package:vidya_app/controller/staff/staff_dashboard_controller.dart';

class StaffDashboardBinding extends Bindings {
  @override
  void dependencies() {
   
    
     Get.put<StaffDashboardController>(StaffDashboardController());
  }
}

