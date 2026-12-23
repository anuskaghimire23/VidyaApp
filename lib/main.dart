
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:vidya_app/bindings/controller_binding.dart';
import 'package:vidya_app/routes/app_pages.dart';
import 'package:vidya_app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local storage before running the app.
  await GetStorage.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vidya App',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),

      // Register controllers.
      initialBinding: ControllerBindings(),

      // App routes.
      getPages: AppPages.pages,

      // Always start from splash.
      initialRoute: AppRoutes.splash,
    );
  }
}
