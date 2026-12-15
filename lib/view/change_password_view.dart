import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/auth_controller.dart';

class ChangePasswordView extends GetView<AuthController> {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    var key = GlobalKey<FormState>();

    return Scaffold(
      backgroundColor: Color(0xFFF1F0F5),
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: Color(0xFF35419B),
        foregroundColor: Colors.white,
        title: Text("Change Password"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Form(
            key: key,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // w1 Title
                Text(
                  "Update your password",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF171C2C),
                  ),
                ),

                Gap(10),

                // w2 Description
                Text(
                  "To keep your account secure. \nChoose a strong, unique password that you don’t use for other sites.",
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),

                Gap(35),

                // w3 password TextField
                Obx(() {
                  return TextFormField(
                    controller: controller.oldPassword,
                    obscureText: controller.obsecure.value,
                    decoration: InputDecoration(
                      hintText: "Old Password",
                      hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          controller.visibility();
                        },
                        icon: Icon(
                          controller.obsecure.value
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 19,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? 'Password Required' : null,
                  );
                }),

                Gap(20),
                Obx(() {
                  return TextFormField(
                    controller: controller.newPassword,
                    obscureText: controller.obsecure.value,
                    decoration: InputDecoration(
                      hintText: "New Password",
                      hintStyle: TextStyle(fontSize: 12, color: Colors.grey),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 18,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          controller.visibility();
                        },
                        icon: Icon(
                          controller.obsecure.value
                              ? Icons.visibility_off
                              : Icons.visibility,
                          size: 19,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? 'Password Required' : null,
                  );
                }),
                Gap(30),

                // w4 Reset Password Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Color(0xFF35419B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),

                    
                    onPressed: () {
                      if (key.currentState!.validate() &&
                          !controller.isChangePasswordLoading.value) {
                        controller.changePassword();
                      }
                    },
                    child: Obx(() {
                      return controller.isChangePasswordLoading.value
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "Change Password",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
