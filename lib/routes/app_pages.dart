import 'package:get/get.dart';
import 'package:vidya_app/bindings/appointment_binding.dart';
import 'package:vidya_app/bindings/dashboard_binding.dart';
import 'package:vidya_app/bindings/leave_request_binding.dart';
import 'package:vidya_app/bindings/academics_binding.dart';
import 'package:vidya_app/bindings/assignment_binding.dart';
import 'package:vidya_app/bindings/attendance_binding.dart';
import 'package:vidya_app/bindings/staff_binding.dart';
import 'package:vidya_app/bindings/transportation_binding.dart';
import 'package:vidya_app/bindings/message_binding.dart';
import 'package:vidya_app/bindings/finance_binding.dart';
import 'package:vidya_app/controller/academics_controller.dart';
import 'package:vidya_app/controller/assignment_resource_controller.dart';
import 'package:vidya_app/controller/event_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';
import 'package:vidya_app/view/academics/assignment_details_view.dart';
import 'package:vidya_app/view/academics/resource_detail_view.dart';
import 'package:vidya_app/view/apply_leave_view.dart';
import 'package:vidya_app/view/academics/assignment_view.dart';
import 'package:vidya_app/view/academics/attendance_view.dart';
import 'package:vidya_app/view/appointment_staff_view.dart';
import 'package:vidya_app/view/appointment_view.dart';
import 'package:vidya_app/view/change_password_view.dart';
import 'package:vidya_app/view/dashboard_view.dart';
import 'package:vidya_app/view/event_view.dart';
import 'package:vidya_app/view/finance_view.dart';
import 'package:vidya_app/view/forgot_password_view.dart';
import 'package:vidya_app/view/leave_req_view.dart';
import 'package:vidya_app/view/login_view.dart';
import 'package:vidya_app/view/message_view.dart';
import 'package:vidya_app/view/my_appointments_view.dart';
import 'package:vidya_app/view/news_view.dart';
import 'package:vidya_app/view/profile_view.dart';
import 'package:vidya_app/view/academics/resources_view.dart';
import 'package:vidya_app/view/academics/subject_view.dart';
import 'package:vidya_app/view/splash_view.dart';
import 'package:vidya_app/view/staff/staff_dashboard_view.dart';
import 'package:vidya_app/view/staff/staff_profile_view.dart';
import 'package:vidya_app/view/transportation_view.dart';

class AppPages {
  static final pages = [
    // Splash
    GetPage(name: AppRoutes.splash, page: () => SplashView()),

    // Login
    GetPage(name: AppRoutes.login, page: () => LoginView()),

    // Dashboard
    GetPage(
      name: AppRoutes.dashboard,
      page: () => DashboardView(),
      binding: DashboardBinding(),
    ),

    // Profile
    GetPage(name: AppRoutes.profile, page: () => ProfileView()),

    // Change Password
    GetPage(name: AppRoutes.changepass, page: () => ChangePasswordView()),

    // Forgot Password
    GetPage(name: AppRoutes.forgotpass, page: () => ForgotPasswordView()),

    // Message
    GetPage(
      name: AppRoutes.message,
      page: () => MessageView(),
      binding: MessageBinding(),
    ),

    // Leave Request
    GetPage(
      name: AppRoutes.leaveRequest,
      page: () => LeaveRequestView(),
      binding: LeaveRequestBinding(),
    ),

    // Apply Leave
    GetPage(name: AppRoutes.applyLeave, page: () => ApplyLeaveView()),

    // Subjects
    GetPage(
      name: AppRoutes.subjects,
      page: () => SubjectsView(),
      binding: AcademicsBinding(),
    ),

    // Assignments
    GetPage(
      name: AppRoutes.assignments,
      page: () => AssignmentView(),
      binding: AssignmentBinding(),
    ),
    GetPage(
  name: AppRoutes.assignmentViewDetail,
  page: () => const AssignmentViewDetail(),
),

    // Attendance
    GetPage(
      name: AppRoutes.attendance,
      page: () => AttendanceView(),
      binding: AttendanceBinding(),
    ),

    // Finance
    GetPage(
      name: AppRoutes.finance,
      page: () => const FinanceView(),
      binding: FinanceBinding(),
    ),

    // Transportation
    GetPage(
      name: AppRoutes.transportation,
      page: () => TransportationView(),
      binding: TransportationBinding(),
    ),

    // News
    GetPage(name: AppRoutes.news, page: () => NewsView()),

    // Resources
    // GetPage(
    //   name: AppRoutes.resources,
    //   page: () => const ResourceView(),
    //   binding: BindingsBuilder(() {
    //     if (!Get.isRegistered<AssignmentResourceController>()) {
    //       Get.put<AssignmentResourceController>(AssignmentResourceController());
    //     }
    //   }),
    // ),
    // Resources
    GetPage(
      name: AppRoutes.resources,
      page: () => const ResourceView(),
      binding: BindingsBuilder(() {
        // Register AcademicsController
        if (!Get.isRegistered<AcademicsController>()) {
          Get.put<AcademicsController>(AcademicsController());
        }

        // Register AssignmentResourceController
        if (!Get.isRegistered<AssignmentResourceController>()) {
          Get.put<AssignmentResourceController>(AssignmentResourceController());
        }
      }),
    ),
    // Resource Details
    GetPage(
      name: AppRoutes.resourceDetails,
      page: () => const ResourceDetailView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<AssignmentResourceController>()) {
          Get.put<AssignmentResourceController>(AssignmentResourceController());
        }
      }),
    ),

    // Events
    GetPage(
      name: AppRoutes.events,
      page: () => const EventsView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<EventController>()) {
          Get.put<EventController>(EventController());
        }
      }),
    ),

    GetPage(
      name: AppRoutes.appointments,
      page: () =>  AppointmentView(),
      binding: AppointmentBinding(),
    ),
    // Appointment Home
    GetPage(
      name: AppRoutes.appointments,
      page: () =>  AppointmentView(),
      binding: AppointmentBinding(),
    ),

    // Staff List and Booking
    GetPage(
      name: AppRoutes.appointmentStaff,
      page: () =>  AppointmentStaffView(),
      binding: AppointmentBinding(),
    ),

    // My Appointment Requests
    GetPage(
      name: AppRoutes.myAppointments,
      page: () =>  MyAppointmentsView(),
      binding: AppointmentBinding(),
    ),

    // Staff
GetPage(
  name: AppRoutes.staffDashboard,
  page: () =>  StaffDashboardView(),
  binding: StaffDashboardBinding(),
),

GetPage(
  name: AppRoutes.staffProfile,
  page: () =>  StaffProfileView(),
),
  ];
}
