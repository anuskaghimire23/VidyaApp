
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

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

  final ImagePicker _picker = ImagePicker();
  final GetStorage _storage = GetStorage();

  File? _selectedImage;

  String? _loadedImageKey;

  bool _initialFetchDone = false;

  @override
  void initState() {
    super.initState();

    authController = Get.find<AuthController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  // Load profile from API
  Future<void> _loadProfile() async {
    await authController.getProfile();

    final profile = authController.profile.value;

    if (profile != null) {
      await _loadSavedImage(profile);
    }

    if (mounted && !_initialFetchDone) {
      setState(() {
        _initialFetchDone = true;
      });
    }
  }

  // Generate separate storage key for each student
  String _getImageKey(ProfileModel profile) {
    final identifiers = [
      profile.reg,
      profile.email,
      profile.mobile,
      profile.phone,
    ];

    final studentId = identifiers.firstWhere(
      (value) => value != null && value.trim().isNotEmpty,
      orElse: () => 'student',
    )!;

    final safeId = studentId.trim().replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );

    return 'profile_image_$safeId';
  }

  // Load previously saved profile picture
  Future<void> _loadSavedImage(ProfileModel profile) async {
    final key = _getImageKey(profile);

    if (_loadedImageKey == key) return;

    _loadedImageKey = key;

    final savedPath = _storage.read<String>(key);

    if (savedPath != null && savedPath.isNotEmpty) {
      final file = File(savedPath);

      if (await file.exists()) {
        if (!mounted) return;

        setState(() {
          _selectedImage = file;
        });

        return;
      } else {
        await _storage.remove(key);
      }
    }

    if (!mounted) return;

    setState(() {
      _selectedImage = null;
    });
  }

  // Pick image from gallery and save permanently
  Future<void> _pickProfileImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return;

      final key = _loadedImageKey;

      if (key == null) {
        Get.snackbar(
          'Error',
          'Please wait until your profile loads.',
        );
        return;
      }

      final directory = await getApplicationDocumentsDirectory();

      final extension = image.path.split('.').last.toLowerCase();

      final safeExtension = RegExp(r'^[a-z0-9]+$').hasMatch(extension)
          ? extension
          : 'jpg';

      final savedFile = File(
        '${directory.path}/${key}.$safeExtension',
      );

      final oldPath = _storage.read<String>(key);

      await File(image.path).copy(savedFile.path);

      await _storage.write(key, savedFile.path);

      // Remove previous image if its path is different
      if (oldPath != null && oldPath != savedFile.path) {
        final oldFile = File(oldPath);

        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      }

      if (!mounted) return;

      setState(() {
        _selectedImage = savedFile;
      });

      Get.snackbar(
        'Success',
        'Profile picture saved successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to select or save image',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Remove profile picture
  Future<void> _removeProfileImage() async {
    final key = _loadedImageKey;

    if (key == null) return;

    try {
      final savedPath = _storage.read<String>(key);

      await _storage.remove(key);

      if (savedPath != null) {
        final file = File(savedPath);

        if (await file.exists()) {
          await file.delete();
        }
      }

      if (!mounted) return;

      setState(() {
        _selectedImage = null;
      });

      Get.snackbar(
        'Success',
        'Profile picture removed',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to remove profile picture',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Show gallery and remove options
  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Color(0xFF35419B),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickProfileImage();
                },
              ),
              if (_selectedImage != null)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                  title: const Text('Remove Profile Picture'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _removeProfileImage();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Obx(() {
          final ProfileModel? profile = authController.profile.value;

          final bool isLoading =
              authController.isProfileLoading.value ||
              !_initialFetchDone;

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
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        size: 18,
                      ),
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
                          GestureDetector(
                            onTap: _showImageOptions,
                            child: Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: CircleAvatar(
                                    radius: 28,
                                    backgroundColor:
                                        const Color(0xFFE8E8E8),
                                    child: ClipOval(
                                      child: _selectedImage != null
                                          ? Image.file(
                                              _selectedImage!,
                                              width: 56,
                                              height: 56,
                                              fit: BoxFit.cover,
                                            )
                                          : photoUrl != null
                                              ? Image.network(
                                                  photoUrl,
                                                  width: 56,
                                                  height: 56,
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (_, _, _) {
                                                    return const Icon(
                                                      Icons.person,
                                                      size: 35,
                                                      color: Colors.grey,
                                                    );
                                                  },
                                                )
                                              : const Icon(
                                                  Icons.person,
                                                  size: 35,
                                                  color: Colors.grey,
                                                ),
                                    ),
                                  ),
                                ),

                                // Camera Icon
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      size: 15,
                                      color: Color(0xFF35419B),
                                    ),
                                  ),
                                ),
                              ],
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
                                      snackPosition:
                                          SnackPosition.BOTTOM,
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
                          CircleAvatar(
                            radius: 17,
                            backgroundColor: Colors.white,
                            child: SvgPicture.asset(
                              'assets/icons/emergency.svg',
                              width: 24,
                              height: 24,
                            ),
                          ),

                          const Gap(12),

                          Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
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
                                _displayText(
                                  profile.parentacontact,
                                ),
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

  // Display text with fallback
  String _displayText(
    String? value, {
    String? fallback,
  }) {
    if (value != null &&
        value.trim().isNotEmpty &&
        value.trim() != 'null') {
      return value.trim();
    }

    if (fallback != null &&
        fallback.trim().isNotEmpty &&
        fallback.trim() != 'null') {
      return fallback.trim();
    }

    return "N/A";
  }

  // Display student name
  String _displayName(ProfileModel profile) {
    final full = profile.fullname?.trim();

    if (full != null && full.isNotEmpty && full != 'null') {
      return full;
    }

    final combined = [
      profile.firstName,
      profile.lastName,
    ]
        .where(
          (e) =>
              e != null &&
              e.trim().isNotEmpty &&
              e.trim() != 'null',
        )
        .map((e) => e!.trim())
        .join(' ');

    return combined.isNotEmpty ? combined : "N/A";
  }

  // Format date
  String _formatDate(DateTime? date) {
    if (date == null) return "N/A";

    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return "$year-$month-$day";
  }

  // Resolve API profile image URL
  String? _resolvePhotoUrl(String? photo) {
    if (photo == null) return null;

    final trimmed = photo.trim();

    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') {
      return null;
    }

    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://')) {
      return trimmed;
    }

    final path =
        trimmed.startsWith('/') ? trimmed.substring(1) : trimmed;

    return "https://stggems.vidyapp.com/$path";
  }
}
