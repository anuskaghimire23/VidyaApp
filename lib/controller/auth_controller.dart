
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

  var isProfileLoading = false.obs;
  var isChangePasswordLoading = false.obs;
  Rxn<StaffProfileModel> staffProfile =
      Rxn<StaffProfileModel>();

  var isStaffProfileLoading = false.obs;
  var isStaffProfileUpdating = false.obs;

  // Staff name controllers
  final TextEditingController staffFirstNameController =
      TextEditingController();

  final TextEditingController staffLastNameController =
      TextEditingController();

  final email = TextEditingController();
  final password = TextEditingController();

  final newPassword = TextEditingController();
  final oldPassword = TextEditingController();
  final confirmPassword = TextEditingController();


  var hidePassword = true.obs;
  var obsecure = true.obs;

  var selectedSchool = "LFES School".obs;
  var isLoading = false.obs;

  LoginModel? loginModel;


  RxMap<String, dynamic> currentUser =
      <String, dynamic>{}.obs;

  RxString userRole = "".obs;

  RxList<String> permissions = <String>[].obs;

  void togglePassword() {
    hidePassword.value = !hidePassword.value;
  }

  void visibility() {
    obsecure.value = !obsecure.value;
  }


  void navigateToDashboard() {
    if (currentUser['is_student'] == false) {
      Get.offAllNamed(AppRoutes.staffDashboard);
    } else {
      Get.offAllNamed(AppRoutes.dashboard);
    }
  }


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
      print("SESSION ERROR: $e");

      await storage.deleteToken();

      Get.offAllNamed(AppRoutes.login);
    }
  }


  Future<void> login() async {
    if (email.text.trim().isEmpty ||
        password.text.isEmpty) {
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

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        if (response.data is! Map) {
          throw Exception("Invalid login response.");
        }

        final responseData =
            Map<String, dynamic>.from(response.data);

        loginModel = LoginModel.fromJson(responseData);

        final token = loginModel?.accessToken;

        if (token == null || token.trim().isEmpty) {
          throw Exception(
            "Access token not found in login response.",
          );
        }

        // Save access token and refresh token
        await storage.saveLogin(
          token.trim(),
          email.text.trim(),
          refreshToken: loginModel?.refreshToken,
        );

        // Fetch current user and permissions
        await getCurrentUser();

        Get.snackbar(
          "Success",
          "Login Successful",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.black,
          colorText: Colors.white,
        );

        // Student or staff dashboard
        navigateToDashboard();
      }
    } on DioException catch (e) {
      print(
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
      print("LOGIN ERROR: $e");

      Get.snackbar(
        "Login Failed",
        e.toString().replaceFirst("Exception: ", ""),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }


  Future<void> getCurrentUser() async {
    final response = await AuthService.fetchCurrentUser();

    if (response.statusCode == 200 &&
        response.data is Map) {
      final rawData =
          Map<String, dynamic>.from(response.data);

      // Support direct or nested API response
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

      // Read permissions
      final permissionData = data["permissions"];

      if (permissionData is List) {
        permissions.assignAll(
          permissionData
              .map((item) => item.toString())
              .toList(),
        );
      } else if (permissionData is Map) {
        permissions.assignAll(
          permissionData.entries
              .where((entry) => entry.value == true)
              .map((entry) => entry.key.toString())
              .toList(),
        );
      }

      print("CURRENT USER: $data");
      print("USER ROLE: ${userRole.value}");
      print("USER PERMISSIONS: ${permissions.toList()}");
    } else {
      throw Exception(
        "Unable to identify current user.",
      );
    }
  }

 Future<void> getProfile() async {
  final isStudent = currentUser['is_student'] == true;

  if (isStudent) {
    await getStudentProfile();
  } else {
    await getStaffProfile();
  }
}

Future<void> getStudentProfile() async {
  try {
    isProfileLoading.value = true;

    final response = await AuthService.fetchProfile();

    if (response.statusCode == 200 && response.data is Map) {
      final responseData = Map<String, dynamic>.from(response.data);

      final profileData = responseData['data'] is Map
          ? Map<String, dynamic>.from(responseData['data'])
          : responseData;

      profile.value = ProfileModel.fromJson(profileData);
    } else {
      throw Exception('Invalid student profile response');
    }
  } catch (e) {
    debugPrint('Student profile error: $e');

    Get.snackbar(
      'Error',
      'Unable to fetch student profile',
    );
  } finally {
    isProfileLoading.value = false;
  }
}

Future<void> getStaffProfile() async {
  try {
    isStaffProfileLoading.value = true;

    final response = await AuthService.fetchStaffProfile();

    debugPrint('STAFF PROFILE STATUS: ${response.statusCode}');
    debugPrint('STAFF PROFILE RESPONSE: ${response.data}');

    if (response.statusCode == 200 && response.data is Map) {
      final responseData =
          Map<String, dynamic>.from(response.data);

      final staffModel =
          StaffProfileModel.fromJson(responseData);

      if (staffModel.success && staffModel.profile != null) {
        staffProfile.value = staffModel;

        // Do not fetch staff name from first_name/last_name.
        // Name and role are already available from /me.
      } else {
        staffProfile.value = null;

        throw Exception(
          'Staff profile or DOB data not found in API response.',
        );
      }
    } else {
      throw Exception('Invalid staff profile response.');
    }
  } on DioException catch (e) {
    debugPrint(
      'STAFF PROFILE API ERROR: ${e.response?.data ?? e.message}',
    );

    Get.snackbar(
      'Error',
      'Unable to fetch staff profile.',
      snackPosition: SnackPosition.BOTTOM,
    );
  } catch (e) {
    debugPrint('STAFF PROFILE ERROR: $e');

    Get.snackbar(
      'Error',
      e.toString().replaceFirst('Exception: ', ''),
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isStaffProfileLoading.value = false;
  }
}

     

  Future<void> updateStaffProfile() async {
    try {
      final firstName =
          staffFirstNameController.text.trim();

      final lastName =
          staffLastNameController.text.trim();

      if (firstName.isEmpty || lastName.isEmpty) {
        Get.snackbar(
          "Validation",
          "First name and last name are required.",
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      isStaffProfileUpdating.value = true;

      final response =
          await AuthService.updateStaffProfile(
        firstName: firstName,
        lastName: lastName,
      );

      if (response.data is Map &&
          response.data['success'] == true) {
        Get.snackbar(
          "Success",
          response.data['message'] ??
              "Profile updated successfully.",
          snackPosition: SnackPosition.BOTTOM,
        );

        // Refresh /me and /web/profile
        await getStaffProfile();
      } else {
        Get.snackbar(
          "Error",
          response.data is Map
              ? response.data['message'] ??
                  "Profile update failed."
              : "Profile update failed.",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on DioException catch (e) {
      print(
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
      print("STAFF PROFILE UPDATE ERROR: $e");

      Get.snackbar(
        "Update Failed",
        e.toString().replaceFirst("Exception: ", ""),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isStaffProfileUpdating.value = false;
    }
  }


  Future<void> changePassword() async {
    try {
      isChangePasswordLoading.value = true;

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

        oldPassword.clear();
        newPassword.clear();
        confirmPassword.clear();

        navigateToDashboard();

        Get.snackbar(
          "Change Password",
          successMessage,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } on DioException catch (e) {
      String errorMessage =
          "Unable to update password.";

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
      Get.snackbar(
        "Change Password Failed",
        e.toString().replaceFirst("Exception: ", ""),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isChangePasswordLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await AuthService.logout();
    } catch (e) {
      print("LOGOUT API ERROR: $e");
    } finally {
      // Always clear local session
      await storage.deleteToken();

      loginModel = null;

      profile.value = null;
      staffProfile.value = null;

      currentUser.clear();
      userRole.value = "";
      permissions.clear();

      password.clear();

      staffFirstNameController.clear();
      staffLastNameController.clear();

      Get.offAllNamed(AppRoutes.login);
    }
  }


  @override
  void onInit() {
    super.onInit();
    checkAuth();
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
