import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/controller/dashboard_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';
import 'package:vidya_app/widgets/category_item_widgets.dart';
import 'package:vidya_app/widgets/small_card_widgets.dart';

class DashboardView extends GetView<DashboardController> {
  final authController = Get.find<AuthController>();

  DashboardView({super.key});

  final GetStorage storage = GetStorage();
  // Get the same image key used in ProfileView.
  String _getImageKey(profile) {
    final identifiers = [
      profile.reg,
      profile.email,
      profile.mobile,
      profile.phone,
    ];

    final studentId = identifiers
        .firstWhere(
          (value) => value != null && value.toString().trim().isNotEmpty,
          orElse: () => 'student',
        )
        .toString()
        .trim();

    final safeId = studentId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');

    return 'profile_image_$safeId';
  }

  // Display the locally saved profile picture.
  Widget _buildProfileImage() {
    return Obx(() {
      final profile = authController.profile.value;

      if (profile == null) {
        return const CircleAvatar(radius: 20, child: Icon(Icons.person));
      }

      final imageKey = _getImageKey(profile);
      final imagePath = storage.read<String>(imageKey);

      // First priority: locally saved profile image.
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

      // Second priority: profile image from API.
      final photo = profile.photo;

      if (photo != null && photo.toString().trim().isNotEmpty) {
        String photoUrl = photo.toString();

        if (!photoUrl.startsWith('http')) {
          photoUrl = 'https://stggems.vidyapp.com/$photoUrl';
        }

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

      // Default image when no profile picture is available.
      return const CircleAvatar(radius: 20, child: Icon(Icons.person));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),

      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // w1 Header
                  Row(
                    children: [
                      // Student Profile Picture
                      _buildProfileImage(),

                      const Gap(10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(() {
                              final profile = authController.profile.value;

                              return Text(
                                "Hi, ${profile?.firstName?.isNotEmpty == true ? profile!.firstName : 'User'}!",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            }),

                            Text(
                              "Have a great day!",
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Profile Menu
                      PopupMenuButton<String>(
                        icon: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.account_circle_outlined,
                            color: Colors.black,
                          ),
                        ),

                        color: Colors.white,
                        elevation: 5,
                        position: PopupMenuPosition.under,
                        offset: Offset(-150, 5),

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),

                        onSelected: (value) {
                          if (value == 'profile') {
                            Get.toNamed(AppRoutes.profile);
                          } else if (value == 'changePassword') {
                            Get.toNamed(AppRoutes.changepass);
                          } else if (value == 'logout') {
                            Get.defaultDialog(
                              title: "Logout",
                              middleText: "Do you want to logout?",
                              textCancel: "No",
                              textConfirm: "Yes",
                              confirmTextColor: Colors.white,
                              buttonColor: Color(0xFF35419B),

                              onCancel: () {
                                Get.back();
                              },

                              onConfirm: () {
                                Get.back();
                                Get.find<AuthController>().logout();
                              },
                            );
                          }
                        },

                        itemBuilder: (context) => [
                          // Profile
                          const PopupMenuItem(
                            value: 'profile',
                            child: Row(
                              children: [
                                Icon(
                                  Icons.account_circle,
                                  color: Color(0xFF35419B),
                                ),
                                Gap(10),
                                Text("Profile"),
                              ],
                            ),
                          ),

                          // Change Password
                          const PopupMenuItem(
                            value: 'changePassword',
                            child: Row(
                              children: [
                                Icon(Icons.key, color: Colors.orange),
                                Gap(10),
                                Text("Change Password"),
                              ],
                            ),
                          ),

                          // Logout
                          const PopupMenuItem(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout, color: Colors.red),
                                Gap(10),
                                Text("Logout"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const Gap(25),

                  // w2 Term and Date
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            // Current Term
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "CURRENT TERM",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),

                                      Obx(() {
                                        if (controller
                                            .isDayCycleLoading
                                            .value) {
                                          return const SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          );
                                        }

                                        return Text(
                                          controller.dayCycle.value == null
                                              ? "--"
                                              : "Cycle ${controller.dayCycle.value!.cycleCount ?? '--'}",
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        );
                                      }),
                                    ],
                                  ),

                                  const Icon(
                                    Icons.donut_large,
                                    color: Color(0xFF35419B),
                                  ),
                                ],
                              ),
                            ),

                            const Gap(10),

                            // Day
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "DAY",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),

                                      Obx(() {
                                        if (controller
                                            .isDayCycleLoading
                                            .value) {
                                          return const SizedBox(
                                            height: 18,
                                            width: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          );
                                        }

                                        return Text(
                                          controller.dayCycle.value == null
                                              ? "--"
                                              : "${controller.dayCycle.value!.dayCount ?? '--'}",
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        );
                                      }),
                                    ],
                                  ),

                                  const Icon(
                                    Icons.calendar_today,
                                    color: Color(0xFF35419B),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Gap(10),

                      // Today Date
                      Expanded(
                        flex: 2,
                        child: Container(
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
                              Row(
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/images/gems.png',
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.contain,
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              const Gap(15),

                              const Text(
                                "TODAY",
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),

                              Text(
                                DateFormat(
                                  'MMM d, yyyy',
                                ).format(DateTime.now()),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),

                              Text(
                                DateFormat('EEEE').format(DateTime.now()),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Gap(25),

                  // w3 Categories
                  const Text(
                    "Categories",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),

                  const Gap(12),

                  // w4 Education Dropdown
                  // Container(
                  //   padding: const EdgeInsets.all(12),
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.circular(20),
                  //   ),
                  //   child: Column(
                  //     children: [
                  //       InkWell(
                  //         onTap: () {
                  //           controller.toggleEducation();
                  //         },
                  //         child: Row(
                  //           children: [
                  //             CircleAvatar(
                  //               backgroundColor: const Color(0xFFFFF5E5),
                  //               child: SvgPicture.asset(
                  //                 'assets/icons/education.svg',
                  //                 width: 20,
                  //                 height: 20,
                  //               ),
                  //             ),

                  //             const Gap(12),

                  //             const Expanded(
                  //               child: Text(
                  //                 "Education",
                  //                 style: TextStyle(
                  //                   fontWeight: FontWeight.bold,
                  //                   fontSize: 13,
                  //                 ),
                  //               ),
                  //             ),

                  //             Obx(() {
                  //               return Icon(
                  //                 controller.educationExpanded.value
                  //                     ? Icons.keyboard_arrow_up
                  //                     : Icons.keyboard_arrow_down,
                  //               );
                  //             }),
                  //           ],
                  //         ),
                  //       ),

                  //       Obx(() {
                  //         if (!controller.educationExpanded.value) {
                  //           return const SizedBox();
                  //         }

                  //         return Column(
                  //           children: [
                  //             const Gap(10),

                  //             // Subjects
                  //             CategoryItem(
                  //               icon: 'assets/icons/subjects.svg',
                  //               title: "Subjects",
                  //               onTap: () {
                  //                 Get.toNamed(AppRoutes.subjects);
                  //               },
                  //             ),

                  //             // Assignments
                  //             CategoryItem(
                  //               icon: 'assets/icons/assignments.svg',
                  //               title: "Assignments",
                  //               onTap: () {
                  //                 Get.toNamed(AppRoutes.assignments);
                  //               },
                  //             ),

                  //             // Resources
                  //             CategoryItem(
                  //               icon: 'assets/icons/resources.svg',
                  //               title: "Resources",
                  //               onTap: () {
                  //                 Get.toNamed(
                  //                   AppRoutes.resources,
                  //                   arguments: 441,
                  //                 );
                  //               },
                  //             ),

                  //             // My Attendance
                  //             CategoryItem(
                  //               icon: 'assets/icons/attendance.svg',
                  //               title: "My Attendance",
                  //               onTap: () {
                  //                 Get.toNamed(AppRoutes.attendance);
                  //               },
                  //             ),
                  //           ],
                  //         );
                  //       }),
                  //     ],
                  //   ),
                  // ),
                  Builder(
                    builder: (context) {
                      final k = MediaQuery.sizeOf(context).width / 586;
                      final radius = BorderRadius.circular(40 * k);

                      return Column(
                        children: [
                          // Container 1: Education
                          Material(
                            color: Colors.white,
                            borderRadius: radius,
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => controller.toggleEducation(),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 19 * k, // same as CategoryItem
                                  vertical: 26 * k,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 65 * k,
                                      height: 65 * k,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF7EB),
                                        borderRadius: BorderRadius.circular(
                                          20 * k,
                                        ),
                                      ),
                                      child: SvgPicture.asset(
                                        'assets/icons/education.svg',
                                        width: 33 * k,
                                        height: 33 * k,
                                        colorFilter: const ColorFilter.mode(
                                          Color(0xFFF59E0B),
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                    Gap(26 * k),
                                    Expanded(
                                      child: Text(
                                        'Education',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 20 * k,
                                          fontWeight: FontWeight.w700,
                                          color: const Color(0xFF0F172A),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: 39 * k,
                                      height: 39 * k,
                                      margin: EdgeInsets.only(right: 24 * k),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFFE2E8F0),
                                        ),
                                      ),
                                      child: Obx(
                                        () => Icon(
                                          controller.educationExpanded.value
                                              ? Icons.keyboard_arrow_up
                                              : Icons.keyboard_arrow_down,
                                          size: 30 * k,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Gap, then container 2: dropdown
                          Obx(() {
                            if (!controller.educationExpanded.value) {
                              return const SizedBox.shrink();
                            }

                            return Padding(
                              padding: EdgeInsets.only(top: 32 * k),
                              child: Material(
                                color: Colors.white,
                                borderRadius: radius,
                                clipBehavior: Clip.antiAlias,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: 7 * k,
                                  ),
                                  child: Column(
                                    children: [
                                      CategoryItem(
                                        icon: 'assets/icons/subjects.svg',
                                        title: 'Subjects',
                                        onTap: () =>
                                            Get.toNamed(AppRoutes.subjects),
                                      ),
                                      CategoryItem(
                                        icon: 'assets/icons/assignments.svg',
                                        title: 'Assignments',
                                        onTap: () =>
                                            Get.toNamed(AppRoutes.assignments),
                                      ),
                                      CategoryItem(
                                        icon: 'assets/icons/resources.svg',
                                        title: 'Resources',
                                        onTap: () => Get.toNamed(
                                          AppRoutes.resources,
                                          arguments: 441,
                                        ),
                                      ),
                                      CategoryItem(
                                        icon: 'assets/icons/attendance.svg',
                                        title: 'My Attendance',
                                        onTap: () =>
                                            Get.toNamed(AppRoutes.attendance),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),

                  const Gap(15),

                  // w5 Other Categories

                  // Events and Finance
                  Row(
                    children: [
                      Expanded(
                        child: SmallCard(
                          title: "Events",
                          subtitle: "Go to \n Calendar",
                          icon: 'assets/icons/events.svg',
                          color: Colors.blue,
                          onTap: () {
                            Get.toNamed(AppRoutes.events);
                          },
                        ),
                      ),

                      const Gap(12),

                      Expanded(
                        child: SmallCard(
                          title: "Finance",
                          subtitle: "Check Your \n Bills",
                          icon: 'assets/icons/finance.svg',
                          color: SmallCard.financeColor,
                          onTap: () {
                            Get.toNamed('/finance');
                          },
                        ),
                      ),
                    ],
                  ),

                  const Gap(12),

                  // Transportation and News
                  Row(
                    children: [
                      Expanded(
                        child: SmallCard(
                          title: "Transportation",
                          subtitle: "Track Your Bus",
                          icon: 'assets/icons/transportation.svg',
                          color: Colors.green,
                          onTap: () {
                            Get.toNamed(AppRoutes.transportation);
                          },
                        ),
                      ),

                      const Gap(12),

                      Expanded(
                        child: SmallCard(
                          title: "News & Notice",
                          subtitle: "Go to News",
                          icon: 'assets/icons/news.svg',
                          color: Colors.pink,
                          onTap: () {
                            Get.toNamed(AppRoutes.news);
                          },
                        ),
                      ),
                    ],
                  ),

                  const Gap(12),

                  const Gap(20),
                ],
              ),
            ),
          ),
        ),
      ),

      // w6 Bottom Navigation
      bottomNavigationBar: const BottomNavBar(currentIndex: 0),
    );
  }
}
