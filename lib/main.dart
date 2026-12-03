import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/bindings/controller_binding.dart';
import 'package:vidya_app/routes/app_pages.dart';
import 'package:vidya_app/view/login_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      
      theme: ThemeData(
        
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      initialBinding: ControllerBindings(),
       getPages: AppPages.pages,
      home:LoginView(),
    );
  }
}
