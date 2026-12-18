
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:vidya_app/controller/auth_controller.dart';

class StaffProfileView extends StatefulWidget {
  const StaffProfileView({super.key});

  @override
  State<StaffProfileView> createState() => _StaffProfileViewState();
}

class _StaffProfileViewState extends State<StaffProfileView> {
  late final AuthController authController;

  final ImagePicker _picker = ImagePicker();
  final GetStorage _storage = GetStorage();

  File? _selectedImage;
  bool _initialFetchDone = false;

  static const Color primaryColor = Color(0xFF35419B);
  static const Color backgroundColor = Color(0xFFF7F7FA);

  // Same image key must be used in StaffDashboardView.
  String get imageKey {
    final staffId =
        authController.currentUser['id']?.toString() ?? 'staff';

    return 'profile_image_staff_$staffId';
  }

  // Name comes from /me API.
  String get staffName {
    return _displayText(
      authController.currentUser['name']?.toString(),
    );
  }

  // Role comes from /me API.
  String get staffRole {
    return _displayText(
      authController.currentUser['role']?.toString(),
    );
  }

  // Photo comes from /me API.
  String? get photoUrl {
    final photo =
        authController.currentUser['photo']?.toString();

    if (photo == null ||
        photo.trim().isEmpty ||
        photo.trim().toLowerCase() == 'null') {
      return null;
    }

    if (photo.startsWith('http://') ||
        photo.startsWith('https://')) {
      return photo;
    }

    final path =
        photo.startsWith('/') ? photo.substring(1) : photo;

    return 'https://stggems.vidyapp.com/$path';
  }

  @override
  void initState() {
    super.initState();

    authController = Get.find<AuthController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProfile();
    });
  }

  // Fetch only staff profile API and load local image.
  Future<void> _loadProfile() async {
    try {
      await authController.getStaffProfile();

      await _loadSavedImage();
    } catch (e) {
      debugPrint('Staff profile loading error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _initialFetchDone = true;
        });
      }
    }
  }

  // Load previously selected staff photo.
  Future<void> _loadSavedImage() async {
    final savedPath = _storage.read<String>(imageKey);

    if (savedPath != null && savedPath.isNotEmpty) {
      final file = File(savedPath);

      if (await file.exists()) {
        if (!mounted) return;

        setState(() {
          _selectedImage = file;
        });

        return;
      } else {
        await _storage.remove(imageKey);
      }
    }

    if (!mounted) return;

    setState(() {
      _selectedImage = null;
    });
  }

  // Pick profile photo.
  Future<void> _pickProfileImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      final directory =
          await getApplicationDocumentsDirectory();

      final extension = image.path.split('.').last.toLowerCase();

      final safeExtension =
          RegExp(r'^[a-z0-9]+$').hasMatch(extension)
              ? extension
              : 'jpg';

      final savedFile = File(
        '${directory.path}/$imageKey.$safeExtension',
      );

      final oldPath = _storage.read<String>(imageKey);

      await File(image.path).copy(savedFile.path);

      await _storage.write(imageKey, savedFile.path);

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
        'Profile photo updated successfully.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint('Profile image error: $e');

      Get.snackbar(
        'Error',
        'Unable to select profile photo.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Remove locally selected photo.
  Future<void> _removeProfileImage() async {
    try {
      final savedPath = _storage.read<String>(imageKey);

      await _storage.remove(imageKey);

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
        'Profile photo removed.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to remove profile photo.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Show image picker options.
  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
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
                  Icons.photo_library_outlined,
                  color: primaryColor,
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
                  title: const Text('Remove Photo'),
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

  // Person icon when no photo is available.
  Widget _personIcon() {
    return Container(
      color: const Color(0xFFE8EAF6),
      alignment: Alignment.center,
      child: const Icon(
        Icons.person,
        size: 48,
        color: primaryColor,
      ),
    );
  }

  // Profile photo.
  Widget _buildProfileImage() {
    Widget image;

    if (_selectedImage != null &&
        _selectedImage!.existsSync()) {
      image = Image.file(
        _selectedImage!,
        width: 90,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _personIcon(),
      );
    } else if (photoUrl != null) {
      image = Image.network(
        photoUrl!,
        width: 90,
        height: 90,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _personIcon(),
      );
    } else {
      image = _personIcon();
    }

    return Stack(
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: SizedBox(
              width: 90,
              height: 90,
              child: image,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: InkWell(
            onTap: _showImageOptions,
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 19,
                color: primaryColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _displayText(String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.trim().toLowerCase() == 'null') {
      return 'N/A';
    }

    return value.trim();
  }

  // Staff profile header.
  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),

          _buildProfileImage(),

          const SizedBox(height: 15),

          Text(
            staffName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            staffRole,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // Only the DOB from staff profile API.
  Widget _buildPersonalDetails() {
    final staff = authController.staffProfile.value?.profile;

    final dob = _displayText(staff?.dobEn);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Personal Details',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Date of Birth',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              Text(
                dob,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.person_off_outlined,
            size: 50,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          const Text('Unable to load staff profile.'),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _initialFetchDone = false;
              });
              _loadProfile();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Obx(() {
          final staff = authController.staffProfile.value?.profile;

          final isLoading =
              authController.isStaffProfileLoading.value;

          if (isLoading && staff == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (staff == null && !_initialFetchDone) {
            return const Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            );
          }

          if (staff == null) {
            return _buildErrorView();
          }

          return RefreshIndicator(
            color: primaryColor,
            onRefresh: _loadProfile,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileHeader(),

                  const SizedBox(height: 18),

                  _buildPersonalDetails(),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
