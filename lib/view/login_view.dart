import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    var key = GlobalKey<FormState>();

    return Scaffold(
      backgroundColor: Color(0xFFF1F0F5),
      body: SafeArea(
        child: Stack(
          children: [
            // Background Design
            Positioned(
              top: -100,
              left: 30,
              child: Container(
                height: 700,
                width: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(150),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Center(
                child: SingleChildScrollView(
                  child: Form(
                    key: key,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // w1 Logo
                        Center(
                          child: Image.asset(
                            "assets/images/logo.png",
                            width: 125,
                            height: 125,
                          ),
                        ),

                        Gap(25),

                        // w2 Title
                        Center(
                          child: Text(
                            "Log In To Your Account",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF171C2C),
                            ),
                          ),
                        ),

                        Gap(45),

                        // w3 Select School
                        Text(
                          "Select School",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Gap(15),

                        // School Dropdown
                        // Center(
                        //   child: Obx(() {
                        //     return DropdownButton<String>(
                        //       value: controller.selectedSchool.value,
                        //       underline: SizedBox(),
                        //       items: [
                        //         DropdownMenuItem(
                        //           value: "LFES School",
                        //           child: Text("LFES School"),
                        //         ),
                        //         DropdownMenuItem(
                        //           value: "Other School",
                        //           child: Text("Other School"),
                        //         ),
                        //       ],
                        //       onChanged: (value) {
                        //         if (value != null) {
                        //           controller.selectedSchool.value = value;
                        //         }
                        //       },
                        //     );
                        //   }),
                        // ),
                        Center(child: Text("LFES School")),

                        Gap(25),

                        // w4 Email
                        TextFormField(
                          controller: controller.email,
                          decoration: InputDecoration(
                            hintText: "E-mail or Username",
                            hintStyle: TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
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
                          ),
                          validator: (value) =>
                              value!.isEmpty ? 'Email Required' : null,
                        ),

                        Gap(15),

                        // w5 Password
                        // Obx(() {
                        //   return TextFormField(
                        //     controller: controller.password,
                        //     obscureText: controller.hidePassword.value,
                        //     decoration: InputDecoration(
                        //       hintText: "Password",
                        //       hintStyle: TextStyle(
                        //         fontSize: 12,
                        //         color: Colors.grey,
                        //       ),
                        //       filled: true,
                        //       fillColor: Colors.white,
                        //       contentPadding: EdgeInsets.symmetric(
                        //         horizontal: 20,
                        //         vertical: 18,
                        //       ),
                        //       border: OutlineInputBorder(
                        //         borderRadius: BorderRadius.circular(30),
                        //         borderSide: BorderSide.none,
                        //       ),
                        //       suffixIcon: IconButton(
                        //         onPressed: () {
                        //           controller.togglePassword();
                        //         },
                        //         icon: Icon(
                        //           controller.hidePassword.value
                        //               ? Icons.visibility_off_outlined
                        //               : Icons.visibility,
                        //           size: 19,
                        //           color: Colors.black,
                        //         ),
                        //       ),
                        //     ),
                        //     validator: (value) =>
                        //         value!.isEmpty ? 'Password Required' : null,
                        //   );
                        // }),
                        // w5 Password
                        Obx(() {
                          return TextFormField(
                            controller: controller.password,
                            obscureText: controller.obsecure.value,
                            decoration: InputDecoration(
                              hintText: "Password",
                              hintStyle: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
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

                        Gap(12),

                        // w6 Forgot Password
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              onTap: () {
                                Get.toNamed(AppRoutes.forgotpass);
                              },
                              child: Text(
                                "Forget Password?",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF35419B),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),

                        Gap(50),

                        // w7 Login Button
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
                              if (key.currentState!.validate()) {
                                controller.login();
                              }
                            },

                            child: Obx(() {
                              return controller.isLoading.value
                                  ? CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : Text(
                                      "Login",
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
            ),
          ],
        ),
      ),
    );
  }
}
