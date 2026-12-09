
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/academics_controller.dart';
import 'package:vidya_app/controller/assignment_controller.dart';
import 'package:vidya_app/controller/attendance_controller.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/controller/chat_contoller.dart';
import 'package:vidya_app/controller/dashboard_controller.dart';
import 'package:vidya_app/controller/finance_controller.dart';
import 'package:vidya_app/controller/leave_req-controller.dart';
import 'package:vidya_app/controller/message_controller.dart';
import 'package:vidya_app/service/chat_service.dart';
import 'package:vidya_app/service/finance_service.dart';

class ControllerBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<DashboardController>(DashboardController(), permanent: true);
    Get.put<LeaveRequestController>(LeaveRequestController(), permanent: true);
    Get.put<AcademicsController>(AcademicsController(), permanent: true);
     Get.put<AttendanceController>(AttendanceController(), permanent: true);
   Get.put<AssignmentController>(AssignmentController(), permanent: true);
  
     
  Get.put<ChatController>(ChatController(service: ChatService(dio: Dio())), permanent: true);
   Get.put<MessageController>(MessageController(), permanent: true);
    // Get.put<FinanceController>(FinanceController(service: FinanceService(dio: Dio())), permanent: true);

  
  Get.put<ChatController>(ChatController(service: ChatService(dio: Dio())), permanent: true);
  }
}
