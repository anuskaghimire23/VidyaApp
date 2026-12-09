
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
      backgroundColor: const Color(0xFF35419B),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,

      onTap: (index) {
        if (index == currentIndex) return;

        switch (index) {
          case 0:
            Get.offAllNamed(AppRoutes.dashboard);
            break;

          case 1:
            Get.offAllNamed(AppRoutes.message);
            break;

          case 2:
            Get.offAllNamed(AppRoutes.leaveRequest);
            break;
        }
      },

      items: const [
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
