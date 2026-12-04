
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/routes/app_routes.dart';

class BottomNavBar extends StatelessWidget {

  final int currentIndex;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      backgroundColor: Color(0xFF35419B),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,

      onTap: (index) {

        if (index == currentIndex) return;

        if (index == 0) {
          Get.offNamed(AppRoutes.dashboard);
        } 
        else if (index == 1) {
          Get.offNamed(AppRoutes.message);
        } 
        else if (index == 2) {
          Get.offNamed(AppRoutes.leaveRequest);
        }

      },

      items: [

        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_outlined),
          label: "Dashboard",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          label: "Message",
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.event_available_outlined),
          label: "Leave Request",
        ),

      ],
    );
  }
}
