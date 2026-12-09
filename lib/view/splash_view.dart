import 'package:flutter/material.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
          Image.asset("assets/images/logo.png",width: 200,height: 200,),
          Text("Vidya",style: TextStyle(fontSize: 30),)
        ],),
      ),
    );
  }
}