
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/storage_controller.dart';
import 'package:vidya_app/model/auth_model/change_pass_model.dart';
import 'package:vidya_app/model/auth_model/profile_model.dart';
import 'package:vidya_app/service/auth_service.dart';


import 'package:vidya_app/model/auth_model/login_model.dart';
import 'package:vidya_app/routes/app_routes.dart';

class AuthController extends GetxController {
  
  Rxn<ProfileModel> profile = Rxn<ProfileModel>();

var isProfileLoading = false.obs;
var isChangePasswordLoading = false.obs;

  var email = TextEditingController();
  var password = TextEditingController();

  var newPassword = TextEditingController();
  var oldPassword = TextEditingController();
  var confirmPassword = TextEditingController();

  var hidePassword = true.obs;
  var selectedSchool = "LFES School".obs;
  var obsecure = true.obs;

  var isLoading = false.obs;

  LoginModel? loginModel;

  void togglePassword() {
    hidePassword.value = !hidePassword.value;
  }

  void visibility() {
    obsecure.value = !obsecure.value;
  }

   void checkAuth() {
   var token = StorageController().getToken();
   if(token!=null){
    // Home page ma jauu token xa vane
    print("Token found: $token");
 
   
     Future.delayed(Duration(seconds: 3), () {
      Get.offNamed(AppRoutes.dashboard);
    });
   }else{
    // Login page ma jauu token xaina vane
    print("Token not found");
     Future.delayed(Duration(seconds: 3), () {
      Get.offNamed(AppRoutes.login);
    });
   }
  }


Future<void> login() async {
  try {
    isLoading.value = true;

    var response = await AuthService.login(
      email.text.trim(),
      password.text.trim(),
    );

    if (response.statusCode == 200) {
      loginModel = LoginModel.fromJson(
        Map<String, dynamic>.from(response.data is Map ? response.data : {}),
      );

      // Save token if present on top-level model (AuthService also saves nested token)
      final token = loginModel?.accessToken;
      if (token != null && token.trim().isNotEmpty) {
        await StorageController().saveLogin(
          token.trim(),
          email.text.trim(),
        );
      }

      Get.snackbar(
        "Success",
        "Login Successful",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black,
     colorText:Colors.white,
      );

      Get.offAllNamed(AppRoutes.dashboard);
    }
  } catch (e) {
    print("LOGIN ERROR: $e");

    Get.snackbar(
      "Login Failed",
      "Invalid email or password",
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isLoading.value = false;
  }
}


// Profile
  Future<void> getProfile() async {
  try {
    isProfileLoading.value = true;

    var response = await AuthService.fetchProfile();

    if (response.statusCode == 200) {
      profile.value = ProfileModel.fromJson(response.data);
    }
  } catch (e) {
    print("Profile Error: $e");

    Get.snackbar(
      "Error",
      "Unable to fetch profile",
      snackPosition: SnackPosition.BOTTOM,
    );
  } finally {
    isProfileLoading.value = false;
  }
}

  // Change Password
  Future<void> changePassword() async {
    try {
      isChangePasswordLoading.value = true;

      final response = await AuthService.resetPassword(
        oldPassword.text.trim(),
        newPassword.text.trim(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ChangePasswordModel? result;
        if (response.data is Map<String, dynamic>) {
          result = ChangePasswordModel.fromJson(
            response.data as Map<String, dynamic>,
          );
        }

        final successMessage =
            (result?.message != null && result!.message!.trim().isNotEmpty)
                ? result.message!.trim()
                : "Password updated successfully.";

        oldPassword.clear();
        newPassword.clear();

        Get.offAllNamed(AppRoutes.dashboard);

        Get.snackbar(
          "Change Password",
          successMessage,
        );
      }
    } on DioException catch (e) {
      String errorMessage = "Unable to update password.";
      final data = e.response?.data;
      if (data is Map) {
        final msg = data["message"] ?? data["error"];
        if (msg != null && msg.toString().trim().isNotEmpty) {
          errorMessage = msg.toString().trim();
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

  // Logout
  Future<void> logout() async {
    try {
      await AuthService.logout();
    } catch (_) {
    } finally {
      await StorageController().deleteToken();
      loginModel = null;
      profile.value = null;
      password.clear();
      Get.offAllNamed(AppRoutes.login);
    }
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    newPassword.dispose();
    oldPassword.dispose();
    confirmPassword.dispose();
    super.onClose();
  }
    @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    checkAuth();
  }

}
