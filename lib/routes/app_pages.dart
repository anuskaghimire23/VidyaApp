import 'package:get/get.dart';
import 'package:vidya_app/bindings/controller_binding.dart';
import 'package:vidya_app/bindings/finance_binding.dart';
import 'package:vidya_app/controller/assignment_resource_controller.dart';
import 'package:vidya_app/controller/event_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';
import 'package:vidya_app/view/academics/resource_detail_view.dart';
import 'package:vidya_app/view/apply_leave_view.dart';
import 'package:vidya_app/view/academics/assignment_view.dart';
import 'package:vidya_app/view/academics/attendance_view.dart';
import 'package:vidya_app/view/change_password_view.dart';
import 'package:vidya_app/view/dashboard_view.dart';
import 'package:vidya_app/view/event_view.dart';
import 'package:vidya_app/view/finance_view.dart';
import 'package:vidya_app/view/forgot_password_view.dart';
import 'package:vidya_app/view/leave_req_view.dart';
import 'package:vidya_app/view/login_view.dart';
import 'package:vidya_app/view/message_view.dart';
import 'package:vidya_app/view/news_view.dart';
import 'package:vidya_app/view/profile_view.dart';
import 'package:vidya_app/view/academics/resources_view.dart';
import 'package:vidya_app/view/academics/subject_view.dart';
import 'package:vidya_app/view/splash_view.dart';
import 'package:vidya_app/view/transporattaion_view.dart';

class AppPages {
  static final pages = [
    GetPage(name:AppRoutes.splash,page:()=> SplashView()),
    GetPage(name: AppRoutes.message, page: () => MessageView()),
    GetPage(name: AppRoutes.dashboard, page: () => DashboardView()),
    GetPage(name: AppRoutes.profile, page: () => ProfileView()),
    GetPage(name: AppRoutes.leaveRequest, page: () => LeaveRequestView()),
    GetPage(name: AppRoutes.forgotpass, page: () => ForgotPasswordView()),
    GetPage(name: AppRoutes.changepass, page: () => ChangePasswordView()),
    GetPage(name: AppRoutes.login, page: () => LoginView()),
    GetPage(name: AppRoutes.applyLeave, page: () => ApplyLeaveView()),
    GetPage(name: AppRoutes.subjects, page: () => SubjectsView()),
    GetPage(name: AppRoutes.assignments, page: () => AssignmentView()),
    // GetPage(name: AppRoutes.resources, page: () => ResourceView()),
    GetPage(name: AppRoutes.attendance, page: () => AttendanceView()),
    // GetPage(name: AppRoutes.events, page: () => EventsView()),
    GetPage(
      name: AppRoutes.finance,
      page: () => const FinanceView(),
      binding: FinanceBinding(),
    ),
    GetPage(name: AppRoutes.transportation, page: () => TransportationView()),
    GetPage(name: AppRoutes.news, page: () => NewsView()),


    //  GetPage(name: AppRoutes.resourceDetails, page: () => ResourceDetailView()),
    GetPage(
      name: AppRoutes.resources,
      page: () => const ResourceView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AssignmentResourceController>()) {
          Get.put(AssignmentResourceController());
        }
      }),
    ),

    GetPage(
      name: AppRoutes.resourceDetails,
      page: () => const ResourceDetailView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AssignmentResourceController>()) {
          Get.put(AssignmentResourceController());
        }
      }),
    ),

    GetPage(
      name: AppRoutes.events,
      page: () => const EventsView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<EventController>()) {
          Get.put(EventController());
        }
      }),
    ),
  ];
}
