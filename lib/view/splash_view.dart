
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/auth_controller.dart';
import 'package:vidya_app/routes/app_routes.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  bool _authCheckStarted = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _authCheckStarted) return;

      _authCheckStarted = true;

      if (Get.isRegistered<AuthController>()) {
        Get.find<AuthController>().checkAuth();
      } else {
        Get.offAllNamed(AppRoutes.login);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/logo.png',
              width: 200,
              height: 200,
            ),
            const SizedBox(height: 12),
            const Text(
              'Vidya',
              style: TextStyle(fontSize: 30),
            ),
          ],
        ),
      ),
    );
  }
}
