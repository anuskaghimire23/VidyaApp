import 'package:get/get.dart';
import 'package:vidya_app/routes/app_routes.dart';
import 'package:vidya_app/view/apply_leave_view.dart';
import 'package:vidya_app/view/assignment_view.dart';
import 'package:vidya_app/view/attendance_view.dart';
import 'package:vidya_app/view/change_password_view.dart';
import 'package:vidya_app/view/dashboard_view.dart';
import 'package:vidya_app/view/event_view.dart';
import 'package:vidya_app/view/finance_view.dart';
import 'package:vidya_app/view/forgot_password_view.dart';
import 'package:vidya_app/view/leave_req_view.dart';
import 'package:vidya_app/view/login_view.dart';
import 'package:vidya_app/view/message_view.dart';
import 'package:vidya_app/view/newsAndNotification_view.dart';
import 'package:vidya_app/view/profile_view.dart';
import 'package:vidya_app/view/resources_view.dart';
import 'package:vidya_app/view/subject_view.dart';
import 'package:vidya_app/view/transporattaion_view.dart';

class AppPages {
  static final pages = [
   
    GetPage(name: AppRoutes.message, page: () => MessageView()),
     GetPage(name: AppRoutes.dashboard, page: () => DashboardView()),
    GetPage(name: AppRoutes.profile, page: () => ProfileView()),
    GetPage(name: AppRoutes.leaveRequest, page: () => LeaveRequestView()),
    GetPage(name: AppRoutes.forgotpass, page: () => ForgotPasswordView()),
    GetPage(name: AppRoutes.changepass, page: () => ChangePasswordView()),
    GetPage(name: AppRoutes.login, page: () => LoginView()),
     GetPage(name: AppRoutes.applyLeave, page: () => ApplyLeaveView()),
    GetPage(name: AppRoutes.subjects, page: () => SubjectView()),
    GetPage(name: AppRoutes.assignments, page: () => AssignmentView()),
    GetPage(name: AppRoutes.resources, page: () => ResourcesView()),
    GetPage(name: AppRoutes.attendance, page: () => AttendanceView()),
    GetPage(name: AppRoutes.events, page: () => EventsView()),
    GetPage(name: AppRoutes.finance, page: () => FinanceView()),
    GetPage(name: AppRoutes.transportation, page: () => TransportationView()),
    GetPage(name: AppRoutes.news, page: () => NewsandnotificationView()),
  ];
}
