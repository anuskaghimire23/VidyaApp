import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/appointment_controller.dart';
import 'package:vidya_app/routes/app_color.dart';
import 'package:vidya_app/routes/app_routes.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class AppointmentView extends GetView<AppointmentController> {
  const AppointmentView({super.key});

  static const Color primaryColor = Color(0xFF35419B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        toolbarHeight: 70,
          backgroundColor:AppColor.primaryColor,
          foregroundColor: Colors.white,
         
        title: const Text("Appointments"),
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Get.offAllNamed('/dashboard');
          },
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            
            const SizedBox(height: 15),
            _appointmentCard(
              icon: Icons.event_note,
              title: 'My Appointment Requests',
              subtitle: 'View your appointment history and status',
              color: Colors.orange,
              onTap: () {
                Get.toNamed(AppRoutes.myAppointments);
              },
            ),
          ],
        ),
      ),
       // Add Leave Request Button
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Color(0xFF35419B),
        foregroundColor: Colors.white,
        onPressed: () {
          Get.toNamed(AppRoutes.appointmentStaff);
        },
        icon: Icon(Icons.add, size: 30),
        label: Text("Book Appointment", style: TextStyle(fontSize: 12)),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(currentIndex: 3),
    );
  }



  Widget _appointmentCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
