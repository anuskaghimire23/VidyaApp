import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:vidya_app/bindings/controller_binding.dart';
import 'package:vidya_app/controller/storage_controller.dart';
import 'package:vidya_app/routes/app_pages.dart';
import 'package:vidya_app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetStorage before starting the app
  await GetStorage.init();

  final savedToken = StorageController().getToken();
  final hasToken = savedToken != null && savedToken.trim().isNotEmpty;

  runApp(
    MyApp(
      initialRoute: hasToken ? AppRoutes.dashboard : AppRoutes.splash,
    ),
  );
}

class MyApp extends StatelessWidget {
  final String? initialRoute;

  const MyApp({super.key, this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Vidya App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
      ),
      initialBinding: ControllerBindings(),
      getPages: AppPages.pages,
      initialRoute: initialRoute ?? AppRoutes.splash,
    );
  }
}
