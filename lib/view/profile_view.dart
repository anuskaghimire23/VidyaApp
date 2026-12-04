import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/model/auth_model/profile_model.dart';
import 'package:vidya_app/widgets/profile_detail_card_widgets.dart';
import 'package:vidya_app/widgets/profile_detail_row_widgets.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  late final AuthController authController;
  bool _initialFetchDone = false;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  Future<void> _loadProfile() async {
    await authController.getProfile();
    if (mounted && !_initialFetchDone) {
      setState(() {
        _initialFetchDone = true;
      });
    }
  }

  String _displayText(String? value, {String? fallback}) {
    if (value != null && value.trim().isNotEmpty && value.trim() != 'null') {
      return value.trim();
    }
    if (fallback != null &&
        fallback.trim().isNotEmpty &&
        fallback.trim() != 'null') {
      return fallback.trim();
    }
    return "N/A";
  }

  String _displayName(ProfileModel profile) {
    final full = profile.fullname?.trim();
    if (full != null && full.isNotEmpty && full != 'null') {
      return full;
    }
    final combined = [profile.firstName, profile.lastName]
        .where((e) => e != null && e.trim().isNotEmpty && e.trim() != 'null')
        .map((e) => e!.trim())
        .join(' ');
    return combined.isNotEmpty ? combined : "N/A";
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "N/A";
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return "$year-$month-$day";
  }

  String? _resolvePhotoUrl(String? photo) {
    if (photo == null) return null;
    final trimmed = photo.trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final path = trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;
    return "https://stggems.vidyapp.com/$path";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Obx(() {
          final ProfileModel? profile = authController.profile.value;
          final bool isLoading =
              authController.isProfileLoading.value || !_initialFetchDone;

          if (profile == null && isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF35419B),
              ),
            );
          }

          if (profile == null) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.arrow_back_ios, size: 18),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.person_off_outlined,
                    size: 48,
                    color: Colors.grey,
                  ),
                  const Gap(12),
                  const Text(
                    "Unable to load profile",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Gap(12),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF35419B),
                    ),
                    onPressed: _loadProfile,
                    child: const Text("Retry"),
                  ),
                  const Spacer(),
                ],
              ),
            );
          }

          final photoUrl = _resolvePhotoUrl(profile.photo);

          return RefreshIndicator(
            color: const Color(0xFF35419B),
            onRefresh: _loadProfile,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Profile Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF35419B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          // Back Button
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  Get.back();
                                },
                                child: const Icon(
                                  Icons.arrow_back_ios,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                            ],
                          ),

                          const Gap(10),

                          // Profile Image
                          CircleAvatar(
                            radius: 31,
                            backgroundColor: Colors.white,
                            child: CircleAvatar(
                              radius: 28,
                              backgroundColor: const Color(0xFFE8E8E8),
                              child: photoUrl != null
                                  ? ClipOval(
                                      child: Image.network(
                                        photoUrl,
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.person,
                                          size: 35,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    )
                                  : const Icon(
                                      Icons.person,
                                      size: 35,
                                      color: Colors.grey,
                                    ),
                            ),
                          ),

                          const Gap(10),

                          // Student Name
                          Text(
                            _displayName(profile),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Gap(5),

                          // Registration Number
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Registration No: ${_displayText(profile.reg)}",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                ),
                              ),
                              const Gap(5),
                              InkWell(
                                onTap: () {
                                  final reg = profile.reg?.trim();
                                  if (reg != null &&
                                      reg.isNotEmpty &&
                                      reg != 'null') {
                                    Clipboard.setData(
                                      ClipboardData(text: reg),
                                    );
                                    Get.snackbar(
                                      "Copied",
                                      "Registration number copied",
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                  }
                                },
                                child: const Icon(
                                  Icons.copy,
                                  color: Colors.white,
                                  size: 12,
                                ),
                              ),
                            ],
                          ),

                          const Gap(7),

                          // Email
                          Text(
                            _displayText(profile.email),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),

                          const Gap(15),
                        ],
                      ),
                    ),

                    const Gap(12),

                    // General Details
                    ProfileDetailCard(
                      title: "General",
                      details: [
                        ProfileDetailRow(
                          title: "Date of Birth",
                          value: _formatDate(profile.doben),
                        ),
                        ProfileDetailRow(
                          title: "Class",
                          value: _displayText(profile.grade?.name),
                        ),
                        ProfileDetailRow(
                          title: "Section",
                          value: _displayText(profile.grade?.section),
                        ),
                        ProfileDetailRow(
                          title: "Roll No",
                          value: _displayText(profile.rollno),
                        ),
                        ProfileDetailRow(
                          title: "Phone Number",
                          value: _displayText(
                            profile.mobile,
                            fallback: profile.phone,
                          ),
                        ),
                        ProfileDetailRow(
                          title: "Transportation",
                          value: _displayText(profile.transport),
                        ),
                        ProfileDetailRow(
                          title: "Bus No",
                          value: _displayText(profile.busName),
                        ),
                      ],
                    ),

                    const Gap(10),

                    // Parent Details
                    ProfileDetailCard(
                      title: "Parent Details",
                      details: [
                        ProfileDetailRow(
                          title: "Name",
                          value: _displayText(profile.parenta),
                        ),
                        ProfileDetailRow(
                          title: "Phone Number",
                          value: _displayText(profile.parentacontact),
                        ),
                      ],
                    ),

                    const Gap(25),

                    // Emergency Number
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEEEE),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 17,
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.notifications_active_outlined,
                              color: Colors.red,
                              size: 20,
                            ),
                          ),

                          const Gap(12),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Emergency Number",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Gap(3),
                              Text(
                                _displayText(profile.parentacontact),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const Gap(30),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
