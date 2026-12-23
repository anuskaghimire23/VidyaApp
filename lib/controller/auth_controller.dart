
import 'package:dio/dio.dart' hide Response;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/storage_controller.dart';
import 'package:vidya_app/model/auth_model/change_pass_model.dart';
import 'package:vidya_app/model/auth_model/profile_model.dart';
import 'package:vidya_app/model/auth_model/login_model.dart';
import 'package:vidya_app/model/staff_model/staff_profile_model.dart';
import 'package:vidya_app/service/auth_service.dart';
import 'package:vidya_app/routes/app_routes.dart';

class AuthController extends GetxController {
  final StorageController storage = StorageController();

  Rxn<ProfileModel> profile = Rxn<ProfileModel>();
  Rxn<StaffProfileModel> staffProfile = Rxn<StaffProfileModel>();

  var isProfileLoading = false.obs;
  var isStaffProfileLoading = false.obs;
  var isStaffProfileUpdating = false.obs;
  var isChangePasswordLoading = false.obs;

  final TextEditingController staffFirstNameController =
      TextEditingController();

  final TextEditingController staffLastNameController =
      TextEditingController();

  final TextEditingController email = TextEditingController();
  final TextEditingController password = TextEditingController();

  final TextEditingController newPassword = TextEditingController();
  final TextEditingController oldPassword = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();

  var hidePassword = true.obs;
  var obsecure = true.obs;

  var selectedSchool = "LFES School".obs;
  var isLoading = false.obs;

  LoginModel? loginModel;

  RxMap<String, dynamic> currentUser = <String, dynamic>{}.obs;
  RxString userRole = "".obs;
  RxList<String> permissions = <String>[].obs;

  void togglePassword() {
    hidePassword.value = !hidePassword.value;
  }

  void visibility() {
    obsecure.value = !obsecure.value;
  }

  // Check whether the logged-in user is a student
  bool get isStudent {
    final value = currentUser['is_student'];

    return value == true || value == 1 || value == '1';
  }

  // Check whether the logged-in user is staff
  bool get isStaff {
    final value = currentUser['is_student'];

    return value == false || value == 0 || value == '0';
  }

  // Navigate according to the logged-in user's role
  void navigateToDashboard() {
    if (isStaff) {
      Get.offAllNamed(AppRoutes.staffDashboard);
    } else if (isStudent) {
      Get.offAllNamed(AppRoutes.dashboard);
    } else {
      debugPrint(
        'NAVIGATION ERROR: Unknown user role: ${currentUser['is_student']}',
      );
    }
  }

  // Check saved login session
  Future<void> checkAuth() async {
    final token = storage.getToken();

    if (token == null || token.isEmpty) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    try {
      await getCurrentUser();
      navigateToDashboard();
    } catch (e) {
      debugPrint('SESSION ERROR: $e');

      await storage.deleteToken();

      currentUser.clear();
      userRole.value = "";
      permissions.clear();

      Get.offAllNamed(AppRoutes.login);
    }
  }

  // Login user
  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      Get.snackbar(
        "Required",
        "Please enter email and password.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;

      final response = await AuthService.login(
        email.text.trim(),
        password.text.trim(),
      );

      if (response.statusCode != 200 &&
          response.statusCode != 201) {
        throw Exception("Unable to login.");
      }

      if (response.data is! Map) {
        throw Exception("Invalid login response.");
      }

      final responseData =
          Map<String, dynamic>.from(response.data);

      loginModel = LoginModel.fromJson(responseData);

      final token = loginModel?.accessToken;

      if (token == null || token.trim().isEmpty) {
        throw Exception("Access token not found in login response.");
      }

      // Save login token
      await storage.saveLogin(
        token.trim(),
        email.text.trim(),
        refreshToken: loginModel?.refreshToken,
      );

      // Clear old user information
      currentUser.clear();
      permissions.clear();
      userRole.value = "";

      // Fetch logged-in user information
      await getCurrentUser();

      if (!isStudent && !isStaff) {
        throw Exception("Unable to identify user role.");
      }

      Get.snackbar(
        "Success",
        "Login Successful",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black,
        colorText: Colors.white,
      );

      navigateToDashboard();
    } on DioException catch (e) {
      debugPrint(
        "LOGIN API ERROR: ${e.response?.data ?? e.message}",
      );

      String message =
          "Unable to login. Please check your credentials.";

      final data = e.response?.data;

      if (data is Map && data["message"] != null) {
        message = data["message"].toString();
      }

      Get.snackbar(
        "Login Failed",
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint("LOGIN ERROR: $e");

      Get.snackbar(
        "Login Failed",
        e.toString().replaceFirst("Exception: ", ""),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Fetch logged-in user information
  Future<void> getCurrentUser() async {
    final response = await AuthService.fetchCurrentUser();

    if (response.statusCode == 200 && response.data is Map) {
      final rawData =
          Map<String, dynamic>.from(response.data);

      final Map<String, dynamic> data =
          rawData["data"] is Map
              ? Map<String, dynamic>.from(rawData["data"])
              : rawData;

      currentUser.assignAll(data);

      await storage.saveUser(data);

      userRole.value =
          data["role"]?.toString() ??
          data["user_type"]?.toString() ??
          "";

      // Read user permissions
      final permissionData = data["permissions"];

      permissions.clear();

      if (permissionData is List) {
        permissions.assignAll(
          permissionData.map((item) => item.toString()).toList(),
        );
      } else if (permissionData is Map) {
        permissions.assignAll(
          permissionData.entries
              .where((entry) =>
                  entry.value == true ||
                  entry.value == 1 ||
                  entry.value == '1')
              .map((entry) => entry.key.toString())
              .toList(),
        );
      }

      debugPrint("CURRENT USER: $data");
      debugPrint("USER ROLE: ${userRole.value}");
      debugPrint("USER PERMISSIONS: ${permissions.toList()}");
    } else {
      throw Exception("Unable to identify current user.");
    }
  }

  // Fetch student or staff profile according to user role
  Future<void> getProfile() async {
    try {
      if (currentUser.isEmpty) {
        await getCurrentUser();
      }

      if (isStudent) {
        debugPrint("PROFILE: Student login");
        await getStudentProfile();
        return;
      }

      if (isStaff) {
        debugPrint("PROFILE: Staff login");
        await getStaffProfile();
        return;
      }

      debugPrint(
        "PROFILE ERROR: Unknown user role: ${currentUser['is_student']}",
      );
    } catch (e) {
      debugPrint("GET PROFILE ERROR: $e");
    }
  }

  // Fetch student profile
  Future<void> getStudentProfile() async {
    try {
      isProfileLoading.value = true;

      final response = await AuthService.fetchProfile();

      if (response.statusCode == 200 && response.data is Map) {
        final responseData =
            Map<String, dynamic>.from(response.data);

        final profileData = responseData['data'] is Map
            ? Map<String, dynamic>.from(responseData['data'])
            : responseData;

        profile.value = ProfileModel.fromJson(profileData);
      } else {
        throw Exception("Invalid student profile response.");
      }
    } catch (e) {
      debugPrint("STUDENT PROFILE ERROR: $e");

      Get.snackbar(
        "Error",
        "Unable to fetch student profile",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isProfileLoading.value = false;
    }
  }

  // Fetch staff profile
 
Future<void> getStaffProfile() async {
  try {
    isStaffProfileLoading.value = true;

    final response = await AuthService.fetchStaffProfile();

    debugPrint('========== STAFF PROFILE API ==========');
    debugPrint('STATUS: ${response.statusCode}');
    debugPrint('RESPONSE: ${response.data}');

    if (response.statusCode == 200 && response.data is Map) {
      final responseData =
          Map<String, dynamic>.from(response.data);

      // IMPORTANT:
      // Pass the complete response to the model.
      // Do not remove the outer data object.
      final parsedProfile =
          StaffProfileModel.fromJson(responseData);

      if (parsedProfile.success && parsedProfile.profile != null) {
        staffProfile.value = parsedProfile;

        debugPrint('STAFF PROFILE ID: ${parsedProfile.profile?.id}');
        debugPrint('STAFF DOB: ${parsedProfile.profile?.dobEn}');
      } else {
        throw Exception(
          'Staff profile data is missing in API response.',
        );
      }
    } else {
      throw Exception(
        'Invalid staff profile response: ${response.statusCode}',
      );
    }
  } on DioException catch (e) {
    debugPrint('========== STAFF PROFILE ERROR ==========');
    debugPrint('URL: ${e.requestOptions.uri}');
    debugPrint('STATUS: ${e.response?.statusCode}');
    debugPrint('RESPONSE: ${e.response?.data}');
    debugPrint('MESSAGE: ${e.message}');

    Get.snackbar(
      'Error',
      'Unable to fetch staff profile',
      snackPosition: SnackPosition.BOTTOM,
    );
  } catch (e, stackTrace) {
    debugPrint('STAFF PROFILE ERROR: $e');
    debugPrint('STACK TRACE: $stackTrace');

    Get.snackbar(
      'Error',
      'Unable to fetch staff profile',
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isStaffProfileLoading.value = false;
  }
}

     

  // Update staff profile
  Future<void> updateStaffProfile() async {
    try {
      final firstName = staffFirstNameController.text.trim();
      final lastName = staffLastNameController.text.trim();

      if (firstName.isEmpty || lastName.isEmpty) {
        Get.snackbar(
          "Validation",
          "First name and last name are required.",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      isStaffProfileUpdating.value = true;

      final response = await AuthService.updateStaffProfile(
        firstName: firstName,
        lastName: lastName,
      );

      if (response.data is Map &&
          response.data['success'] == true) {
        Get.snackbar(
          "Success",
          response.data['message']?.toString() ??
              "Profile updated successfully.",
          snackPosition: SnackPosition.BOTTOM,
        );

        // Refresh staff profile
        await getStaffProfile();

        // Refresh current user information
        await getCurrentUser();
      } else {
        final message = response.data is Map
            ? response.data['message']?.toString() ??
                "Profile update failed."
            : "Profile update failed.";

        Get.snackbar(
          "Error",
          message,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on DioException catch (e) {
      debugPrint(
        "STAFF PROFILE UPDATE ERROR: ${e.response?.data ?? e.message}",
      );

      String message = "Unable to update staff profile.";

      final data = e.response?.data;

      if (data is Map && data['message'] != null) {
        message = data['message'].toString();
      }

      Get.snackbar(
        "Update Failed",
        message,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      debugPrint("STAFF PROFILE UPDATE ERROR: $e");

      Get.snackbar(
        "Update Failed",
        e.toString().replaceFirst("Exception: ", ""),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isStaffProfileUpdating.value = false;
    }
  }

  // Change password

// Change password
Future<void> changePassword() async {
  try {
    // Validate old and new password
    if (oldPassword.text.trim().isEmpty ||
        newPassword.text.trim().isEmpty) {
      Get.snackbar(
        "Required",
        "Please enter your old and new password.",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isChangePasswordLoading.value = true;

    // Call change password API
    final response = await AuthService.resetPassword(
      oldPassword.text.trim(),
      newPassword.text.trim(),
    );

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      ChangePasswordModel? result;

      if (response.data is Map) {
        result = ChangePasswordModel.fromJson(
          Map<String, dynamic>.from(response.data),
        );
      }

      final successMessage =
          (result?.message != null &&
                  result!.message!.trim().isNotEmpty)
              ? result.message!.trim()
              : "Password updated successfully.";

      // Clear password fields after success
      oldPassword.clear();
      newPassword.clear();

      Get.snackbar(
        "Success",
        successMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        "Change Password Failed",
        "Unable to update password. Please try again.",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  } on DioException catch (e) {
    debugPrint(
      "CHANGE PASSWORD ERROR: ${e.response?.data ?? e.message}",
    );

    String errorMessage = "Unable to update password.";

    final data = e.response?.data;

    if (data is Map) {
      final msg = data["message"] ?? data["error"];

      if (msg != null) {
        errorMessage = msg.toString();
      }
    }

    Get.snackbar(
      "Change Password Failed",
      errorMessage,
      snackPosition: SnackPosition.BOTTOM,
    );
  } catch (e) {
    debugPrint("CHANGE PASSWORD ERROR: $e");

    Get.snackbar(
      "Change Password Failed",
      e.toString().replaceFirst("Exception: ", ""),
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isChangePasswordLoading.value = false;
  }
}

  // Logout user
  Future<void> logout() async {
    try {
      await AuthService.logout();
    } catch (e) {
      debugPrint("LOGOUT API ERROR: $e");
    } finally {
      // Clear local login session
      await storage.deleteToken();

      loginModel = null;

      profile.value = null;
      staffProfile.value = null;

      currentUser.clear();
      userRole.value = "";
      permissions.clear();

      email.clear();
      password.clear();

      oldPassword.clear();
      newPassword.clear();
      confirmPassword.clear();

      staffFirstNameController.clear();
      staffLastNameController.clear();

      Get.offAllNamed(AppRoutes.login);
    }
  }

  // Lifecycle
 @override
void onInit() {
  super.onInit();

  // Do not call checkAuth() here.
  // SplashView handles authentication checking.
}

@override
void onClose() {
  email.dispose();
  password.dispose();

  newPassword.dispose();
  oldPassword.dispose();
  confirmPassword.dispose();

  staffFirstNameController.dispose();
  staffLastNameController.dispose();

  super.onClose();
}
}
