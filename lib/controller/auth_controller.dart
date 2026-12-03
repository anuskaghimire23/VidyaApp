import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {



var email = TextEditingController();
var password = TextEditingController();
var newPassword = TextEditingController();
var oldPassword = TextEditingController();
var confirmPassword = TextEditingController();

var hidePassword = true.obs;

var selectedSchool = "LFES School".obs;
 var obsecure = true.obs;

void togglePassword() {
  hidePassword.value = !hidePassword.value;
}
void visibility(){
    obsecure.value = !obsecure.value;
  }
}
