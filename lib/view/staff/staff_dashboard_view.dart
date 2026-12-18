
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/controller/staff/staff_dashboard_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';

class StaffDashboardView extends GetView<StaffDashboardController> {
  var authController= Get.find<AuthController>();
   StaffDashboardView({super.key});

  static const Color primaryColor = Color(0xFF35419B);
  static const Color backgroundColor = Color(0xFFF7F7FA);
  

  final GetStorage storage =  GetStorage();

  Map<String, dynamic> mapData(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return {};
  }

  List<dynamic> listData(dynamic value) {
    if (value is List) return value;
    return [];
  }

  String displayValue(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return "N/A";
    }
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Obx(() {
          final dashboard = controller.dashboard.value;

          if (controller.isLoading.value && dashboard == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (dashboard == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 55,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  Text(controller.errorMessage.value),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: controller.fetchDashboard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("Retry"),
                  ),
                ],
              ),
            );
          }

          final dashboardData = dashboard.dashboard;

          final attendance = mapData(dashboardData["attendance"]);
          final students = mapData(dashboardData["students"]);
          final leave = mapData(dashboardData["leave"]);
          final appointments = mapData(dashboardData["appointments"]);
          final today = mapData(dashboardData["today"]);
          final scope = mapData(dashboardData["scope"]);

          final previousAttendance = mapData(attendance["previous"]);

          final events = listData(dashboardData["events"]);
          final grades = listData(students["byGrade"]);
          final notTaken = listData(attendance["notTaken"]);

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: controller.fetchDashboard,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // HEADER
                _buildHeader(authController),

                const SizedBox(height: 25),

                // DATE AND SCHOOL STATUS
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          _dateInfoCard(
                            title: "SCHOOL STATUS",
                            value: today["isSchoolDay"] == true
                                ? "School Day"
                                : "Non-school Day",
                            icon: Icons.school_outlined,
                          ),
                          const SizedBox(height: 10),
                          _dateInfoCard(
                            title: "ATTENDANCE SCOPE",
                            value: displayValue(scope["classes"]),
                            icon: Icons.groups_outlined,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _todayCard(date: today["date"]),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // OVERVIEW
                _sectionTitle("Overview"),

                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.65,
                  children: [
                    _statCard(
                      title: "Total Students",
                      value: displayValue(students["total"]),
                      icon: Icons.people_outline,
                      color: Colors.blue,
                    ),
                    _statCard(
                      title: "Attendance",
                      value: displayValue(attendance["total"]),
                      icon: Icons.fact_check_outlined,
                      color: Colors.green,
                    ),
                    _statCard(
                      title: "Pending Leaves",
                      value: displayValue(leave["pending"]),
                      icon: Icons.event_busy_outlined,
                      color: Colors.orange,
                    ),
                    _statCard(
                      title: "Bus Students",
                      value: displayValue(students["bus"]),
                      icon: Icons.directions_bus_outlined,
                      color: Colors.purple,
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // CATEGORIES
                _sectionTitle("Categories"),

                const SizedBox(height: 12),

                _categoryCard(
                  title: "Attendance",
                  subtitle: "View attendance overview",
                  icon: Icons.fact_check_outlined,
                  color: Colors.green,
                  value: previousAttendance["rate"] == null
                      ? "N/A"
                      : "${previousAttendance["rate"]}%",
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _smallCategoryCard(
                        title: "Leave Requests",
                        subtitle: "Pending requests",
                        icon: Icons.event_note_outlined,
                        color: Colors.orange,
                        value: displayValue(leave["pending"]),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _smallCategoryCard(
                        title: "Appointments",
                        subtitle: "Upcoming",
                        icon: Icons.calendar_month_outlined,
                        color: Colors.blue,
                        value: listData(appointments["upcoming"])
                            .length
                            .toString(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _smallCategoryCard(
                        title: "Events",
                        subtitle: "School events",
                        icon: Icons.event_available_outlined,
                        color: Colors.pink,
                        value: events.length.toString(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _smallCategoryCard(
                        title: "Students",
                        subtitle: "By grade",
                        icon: Icons.school_outlined,
                        color: Colors.indigo,
                        value: grades.length.toString(),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // ATTENDANCE DETAILS
                _sectionTitle("Attendance Overview"),

                const SizedBox(height: 12),

                _infoCard(
                  icon: Icons.bar_chart,
                  title: "Previous Attendance Rate",
                  value: previousAttendance["rate"] == null
                      ? "N/A"
                      : "${previousAttendance["rate"]}%",
                  subtitle:
                      "Date: ${displayValue(previousAttendance["date"])}",
                ),

                const SizedBox(height: 12),

                _infoCard(
                  icon: Icons.warning_amber_rounded,
                  title: "Attendance Not Taken",
                  value: "${notTaken.length} Classes",
                  subtitle: "Classes where attendance is pending",
                ),

                const SizedBox(height: 25),

                // LEAVE REQUESTS
                _sectionTitle("Leave Requests"),

                const SizedBox(height: 12),

                _infoCard(
                  icon: Icons.pending_actions,
                  title: "Oldest Pending Request",
                  value: leave["oldestDays"] == null
                      ? "N/A"
                      : "${leave["oldestDays"]} Days",
                  subtitle: "Age of the oldest pending request",
                ),

                const SizedBox(height: 25),

                // EVENTS
                _sectionTitle("Events"),

                const SizedBox(height: 12),

                if (events.isEmpty)
                  _emptyText("No events available.")
                else
                  ...events.map((item) {
                    final event = mapData(item);

                    return _infoCard(
                      icon: Icons.event_outlined,
                      title: displayValue(event["title"]),
                      value: displayValue(event["date"]),
                      subtitle:
                          "Venue: ${displayValue(event["venue"])}",
                    );
                  }),

                const SizedBox(height: 20),
              ],
            ),
          );
        }),
      ),
    );
  }

  // PROFILE IMAGE KEY
  // Must match StaffProfileView.

  String _getStaffImageKey(Map<String, dynamic> user) {
    final staffId =
    authController.currentUser['id']?.toString() ?? 'staff';

final imagePath = GetStorage().read<String>(
  'profile_image_staff_$staffId',
);

    return 'profile_image_staff_$staffId';
  }

  // PROFILE IMAGE BESIDE GREETING

  Widget _buildStaffProfileImage(Map<String, dynamic> user) {
    final imagePath = storage.read<String>(
      _getStaffImageKey(user),
    );

    // First priority: locally selected profile image.
    if (imagePath != null && File(imagePath).existsSync()) {
      return CircleAvatar(
        radius: 20,
        backgroundColor: Colors.white,
        child: ClipOval(
          child: SizedBox(
            width: 40,
            height: 40,
            child: Image.file(
              File(imagePath),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.person, size: 25);
              },
            ),
          ),
        ),
      );
    }

    // Second priority: API profile image.
    final photo = user['photo']?.toString() ?? '';

    if (photo.trim().isNotEmpty &&
        photo.trim().toLowerCase() != 'null') {
      final photoPath = photo.startsWith('/')
          ? photo.substring(1)
          : photo;

      final photoUrl = photo.startsWith('http')
          ? photo
          : 'https://stggems.vidyapp.com/$photoPath';

      return CircleAvatar(
        radius: 20,
        backgroundColor: Colors.white,
        child: ClipOval(
          child: SizedBox(
            width: 40,
            height: 40,
            child: Image.network(
              photoUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.person, size: 25);
              },
            ),
          ),
        ),
      );
    }

    return const CircleAvatar(
      radius: 20,
      backgroundColor: Colors.white,
      child: Icon(
        Icons.person,
        color: primaryColor,
      ),
    );
  }

  // LOGOUT CONFIRMATION
  // Existing logout implementation preserved.

  void _showLogoutConfirmation() {
    Get.defaultDialog(
      title: 'Logout',
      middleText: 'Do you want to logout?',
      textCancel: 'No',
      textConfirm: 'Yes',
      confirmTextColor: Colors.white,
      buttonColor: primaryColor,
      onCancel: () {},
      onConfirm: () {
        Get.back();
        Get.find<AuthController>().logout();
      },
    );
  }

  // HEADER

  Widget _buildHeader(AuthController authController) {
    return Obx(() {
      final user = Map<String, dynamic>.from(
        authController.currentUser,
      );

      final rawName = user['name']?.toString().trim() ?? '';
      final name = rawName.isNotEmpty ? rawName : 'Staff';

      return Row(
        children: [
          _buildStaffProfileImage(user),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, ${name.split(' ').first}!',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252525),
                  ),
                ),
                const Text(
                  'Have a great day!',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          // PROFILE MENU
          PopupMenuButton<String>(
            icon: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.account_circle_outlined,
                color: Colors.black,
              ),
            ),
            color: Colors.white,
            elevation: 5,
            position: PopupMenuPosition.under,
            offset: const Offset(-150, 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onSelected: (value) {
              if (value == 'profile') {
               Get.toNamed(AppRoutes.staffProfile);
              } else if (value == 'changePassword') {
                Get.toNamed(AppRoutes.changepass);
              } else if (value == 'logout') {
                _showLogoutConfirmation();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(
                      Icons.account_circle,
                      color: primaryColor,
                    ),
                    SizedBox(width: 10),
                    Text('Profile'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'changePassword',
                child: Row(
                  children: [
                    Icon(
                      Icons.key,
                      color: Colors.orange,
                    ),
                    SizedBox(width: 10),
                    Text('Change Password'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(
                      Icons.logout,
                      color: Colors.red,
                    ),
                    SizedBox(width: 10),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      );
    });
  }

  // DATE AND SCHOOL STATUS CARD

  Widget _dateInfoCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            icon,
            color: primaryColor,
            size: 22,
          ),
        ],
      ),
    );
  }

  // TODAY CARD

  Widget _todayCard({dynamic date}) {
    DateTime dateTime = DateTime.now();

    if (date != null) {
      try {
        dateTime = DateTime.parse(date.toString());
      } catch (_) {}
    }

    return Container(
      height: 145,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.calendar_month,
            color: primaryColor,
            size: 35,
          ),
          const SizedBox(height: 12),
          const Text(
            "TODAY",
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey,
            ),
          ),
          Text(
            DateFormat("MMM d, yyyy").format(dateTime),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            DateFormat("EEEE").format(dateTime),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // OVERVIEW STAT CARD

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 19,
            backgroundColor: color.withOpacity(0.10),
            child: Icon(
              icon,
              color: color,
              size: 21,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  title,
                  maxLines: 2,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // CATEGORY CARD

  Widget _categoryCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: color.withOpacity(0.10),
            child: Icon(
              icon,
              color: color,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  // SMALL CATEGORY CARD

  Widget _smallCategoryCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String value,
  }) {
    return Container(
      height: 115,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: color.withOpacity(0.10),
                child: Icon(
                  icon,
                  color: color,
                  size: 19,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // INFORMATION CARD

  Widget _infoCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFE8E9F5),
            child: Icon(
              icon,
              color: primaryColor,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE

  Widget _emptyText(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
    );
  }
}
