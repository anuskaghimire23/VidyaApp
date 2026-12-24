import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:vidya_app/widgets/small_card_widgets.dart';

class DashboardView extends GetView<DashboardController> {
  final authController = Get.find<AuthController>();

  DashboardView({super.key});

  final GetStorage storage = GetStorage();

  static const Color primary = Color(0xFF35419B);
  static const Color dark = Color(0xFF0F172A);
  static const Color muted = Color(0xFF64748B);

  TextStyle _font(double size, [FontWeight w = FontWeight.w700, Color c = dark]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: w,
        color: c,
        height: 1.35,
      );

  BoxDecoration _card(double radius) => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      );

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
    // Figma frame is treated as 375 wide.
    final k = (MediaQuery.sizeOf(context).width / 375).clamp(0.85, 1.3);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FC),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(17 * k, 10 * k, 17 * k, 20 * k),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _header(k),
                Gap(19 * k),
                _termAndDate(k),
                Gap(22 * k),
                Text("Categories", style: _font(18 * k)),
                Gap(13 * k),
                _education(k),
                Gap(13 * k),
                _smallCards(k),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const BottomNavBar(currentIndex: 0),
      ),
    );
  }

  Widget _header(double k) {
    return Row(
      children: [
        SizedBox(
          width: 52 * k,
          height: 52 * k,
          child: FittedBox(child: _buildProfileImage()),
        ),
        Gap(11 * k),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final profile = authController.profile.value;

                return Text(
                  "Hi, ${profile?.firstName?.isNotEmpty == true ? profile!.firstName : 'User'}!",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _font(20 * k),
                );
              }),
              Text(
                "Have a great day!",
                style: _font(13 * k, FontWeight.w500, muted),
              ),
            ],
          ),
        ),
        _profileMenu(k),
      ],
    );
  }

  Widget _profileMenu(double k) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      icon: Container(
        width: 44 * k,
        height: 44 * k,
        decoration: _card(22 * k),
        child: Icon(Icons.account_circle, size: 21 * k, color: dark),
      ),
      color: Colors.white,
      elevation: 5,
      position: PopupMenuPosition.under,
      offset: const Offset(-150, 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
            buttonColor: primary,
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
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'profile',
          child: Row(
            children: [
              Icon(Icons.account_circle, color: primary),
              Gap(10),
              Text("Profile"),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'changePassword',
          child: Row(
            children: [
              Icon(Icons.key, color: Colors.orange),
              Gap(10),
              Text("Change Password"),
            ],
          ),
        ),
        PopupMenuItem(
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
    );
  }

  Widget _termAndDate(double k) {
    final now = DateTime.now();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              Obx(() {
                final cycle = controller.dayCycle.value?.cycleCount;
                return _infoCard(
                  k,
                  label: "CURRENT TERM",
                  value: cycle == null ? "--" : "Cycle $cycle",
                  trailing: _cycleRing(k, cycle),
                );
              }),
              Gap(18 * k),
              Obx(() {
                final day = controller.dayCycle.value?.dayCount;
                return _infoCard(
                  k,
                  label: "DAY",
                  value: day == null ? "--" : "$day",
                  trailing: _dayIcon(k, day),
                );
              }),
            ],
          ),
        ),
        Gap(13 * k),
        Expanded(
          child: Container(
            constraints: BoxConstraints(minHeight: 160 * k),
            padding: EdgeInsets.all(16 * k),
            decoration: _card(20 * k),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset(
                      'assets/images/gems.png',
                      width: 38 * k,
                      height: 46 * k,
                    ),
                    
                  ],
                ),
                Gap(16 * k),
                Text("TODAY", style: _font(12 * k, FontWeight.w500, muted)),
                Gap(3 * k),
                Text(
                  DateFormat('MMM d, yyyy').format(now),
                  style: _font(17 * k),
                ),
                Text(DateFormat('EEEE').format(now), style: _font(17 * k)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoCard(
    double k, {
    required String label,
    required String value,
    required Widget trailing,
  }) {
    return Container(
      height: 71 * k,
      padding: EdgeInsets.symmetric(horizontal: 12 * k),
      decoration: _card(20 * k),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: _font(12 * k, FontWeight.w500, muted)),
                  Obx(
                    () => controller.isDayCycleLoading.value
                        ? SizedBox(
                            width: 18 * k,
                            height: 18 * k,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : Text(value, style: _font(17 * k)),
                  ),
                ],
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _cycleRing(double k, Object? cycle) {
    // Set this from your API to show progress such as "3/6".
    const int? totalCycles = null;
    final current = int.tryParse('$cycle');
    final hasProgress = totalCycles != null && current != null;

    return SizedBox(
      width: 33 * k,
      height: 33 * k,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CircularProgressIndicator(
              value: hasProgress ? current / totalCycles : 0,
              strokeWidth: 3 * k,
              color: primary,
              backgroundColor: const Color(0xFFE2E4F3),
            ),
          ),
          Text(
            hasProgress ? '$current/$totalCycles' : '${cycle ?? '--'}',
            style: _font(9 * k, FontWeight.w700, primary),
          ),
        ],
      ),
    );
  }

  Widget _dayIcon(double k, Object? day) {
    return Container(
      width: 32 * k,
      height: 31 * k,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8 * k),
        border: Border.all(color: const Color(0xFFD5D8EE)),
      ),
      child: Column(
        children: [
          Container(height: 9 * k, color: primary),
          Expanded(
            child: Center(
              child: FittedBox(
                child: Text(
                  day == null ? '--' : '$day'.padLeft(2, '0'),
                  style: _font(10 * k, FontWeight.w700, primary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _education(double k) {
    return Column(
      children: [
        Container(
          decoration: _card(20 * k),
          child: _menuRow(
            k,
            height: 78 * k,
            icon: 'assets/icons/education.svg',
            title: 'Education',
            iconColor: const Color(0xFFF59E0B),
            iconBackground: const Color(0xFFFEF7EB),
            onTap: () => controller.toggleEducation(),
            trailing: Container(
              width: 26 * k,
              height: 26 * k,
              margin: EdgeInsets.only(right: 17 * k),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Obx(
                () => Icon(
                  controller.educationExpanded.value
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 19 * k,
                ),
              ),
            ),
          ),
        ),
        Obx(() {
          if (!controller.educationExpanded.value) {
            return const SizedBox.shrink();
          }

          return Container(
            margin: EdgeInsets.only(top: 13 * k),
            padding: EdgeInsets.symmetric(vertical: 3 * k),
            decoration: _card(20 * k),
            child: Column(
              children: [
                _menuRow(
                  k,
                  icon: 'assets/icons/subjects.svg',
                  title: 'Subjects',
                  onTap: () => Get.toNamed(AppRoutes.subjects),
                ),
                _menuRow(
                  k,
                  icon: 'assets/icons/assignments.svg',
                  title: 'Assignments',
                  onTap: () => Get.toNamed(AppRoutes.assignments),
                ),
                _menuRow(
                  k,
                  icon: 'assets/icons/resources.svg',
                  title: 'Resources',
                  onTap: () =>
                      Get.toNamed(AppRoutes.resources, arguments: 441),
                ),
                _menuRow(
                  k,
                  icon: 'assets/icons/attendance.svg',
                  title: 'My Attendance',
                  onTap: () => Get.toNamed(AppRoutes.attendance),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _menuRow(
    double k, {
    required String icon,
    required String title,
    required VoidCallback onTap,
    double? height,
    Color iconColor = primary,
    Color iconBackground = const Color(0xFFF0F1F9),
    Widget? trailing,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20 * k),
        onTap: onTap,
        child: SizedBox(
          height: height ?? 60 * k,
          child: Row(
            children: [
              Gap(11 * k),
              Container(
                width: 43 * k,
                height: 43 * k,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12 * k),
                ),
                child: SvgPicture.asset(
                  icon,
                  width: 22 * k,
                  height: 22 * k,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                ),
              ),
              Gap(17 * k),
              Expanded(child: Text(title, style: _font(15 * k))),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _smallCards(double k) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: SmallCard(
                title: "Events",
                subtitle: "Go to\nCalendar",
                icon: 'assets/icons/events.svg',
                color: Colors.blue,
                onTap: () => Get.toNamed(AppRoutes.events),
              ),
            ),
            Gap(13 * k),
            Expanded(
              child: SmallCard(
                title: "Finance",
                subtitle: "Check Your\nBills",
                icon: 'assets/icons/finance.svg',
                color: SmallCard.financeColor,
                onTap: () => Get.toNamed('/finance'),
              ),
            ),
          ],
        ),
        Gap(13 * k),
        Row(
          children: [
            Expanded(
              child: SmallCard(
                title: "Transportation",
                subtitle: "Track Your Bus",
                icon: 'assets/icons/transportation.svg',
                color: Colors.green,
                onTap: () => Get.toNamed(AppRoutes.transportation),
              ),
            ),
            Gap(13 * k),
            Expanded(
              child: SmallCard(
                title: "News & Notice",
                subtitle: "Go to News",
                icon: 'assets/icons/news.svg',
                color: Colors.pink,
                onTap: () => Get.toNamed(AppRoutes.news),
              ),
            ),
          ],
        ),
      ],
    );
  }
}