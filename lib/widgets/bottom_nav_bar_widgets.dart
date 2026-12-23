
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vidya_app/routes/app_routes.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
  });

  static const Color primaryColor = Color(0xFF35419B);

  Widget _navIcon({
    required int index,
    required Widget icon,
  }) {
    final bool isSelected = currentIndex == index;

    return Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: icon,
    );
  }

  Widget _svgIcon(String asset, int index) {
    final bool isSelected = currentIndex == index;

    return _navIcon(
      index: index,
      icon: SvgPicture.asset(
        asset,
        width: 24,
        height: 24,
        colorFilter: ColorFilter.mode(
          isSelected ? primaryColor : Colors.white70,
          BlendMode.srcIn,
        ),
      ),
    );
  }

  Widget _normalIcon(IconData icon, int index) {
    final bool isSelected = currentIndex == index;

    return _navIcon(
      index: index,
      icon: Icon(
        icon,
        size: 24,
        color: isSelected ? primaryColor : Colors.white70,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        backgroundColor: primaryColor,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 12,
        unselectedFontSize: 12,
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
            case 3:
              Get.offAllNamed(AppRoutes.appointments);
              break;
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: _svgIcon('assets/icons/dashboard.svg', 0),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: _normalIcon(Icons.chat_bubble_outline, 1),
            label: 'Message',
          ),
          BottomNavigationBarItem(
            icon: _svgIcon('assets/icons/leaverequest.svg', 2),
            label: 'Leave Request',
          ),
          BottomNavigationBarItem(
            icon: _normalIcon(Icons.calendar_today_outlined, 3),
            label: 'Appointments',
          ),
        ],
      ),
    );
  }
}
