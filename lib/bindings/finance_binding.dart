
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/finance_controller.dart';
import 'package:vidya_app/service/finance_service.dart';


class FinanceBinding extends Bindings {
  // @override
  // void dependencies() {

//     Get.put<FinanceService>(
//   FinanceService(dio: Get.find<Dio>()),
// );

// Get.put<FinanceController>(
//   FinanceController(
//     service: Get.find<FinanceService>(),
//   ),
// );
  // }
  @override
void dependencies() {
  print('FINANCE BINDING CALLED');

  Get.put<FinanceService>(
    FinanceService(dio: Dio()),
  );

  Get.put<FinanceController>(
    FinanceController(
      service: Get.find<FinanceService>(),
    ),
  );
}
}
