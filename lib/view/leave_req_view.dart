import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/leave_req-controller.dart';
import 'package:vidya_app/routes/app_color.dart';

import 'package:vidya_app/routes/app_routes.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class LeaveRequestView extends GetView<LeaveRequestController> {
  const LeaveRequestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),

      appBar: AppBar(
         toolbarHeight: 70,
          backgroundColor:AppColor.primaryColor,
          foregroundColor: Colors.white,
         
        title: const Text("Leave Request"),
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
        child: Obx(() {
          print("UI LEAVE COUNT: ${controller.leaveRequests.length}");

          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.leaveRequests.isEmpty) {
            return const Center(child: Text("No Leave Requests Yet"));
          }

          // return ListView.builder(
          //   itemCount: controller.leaveRequests.length,
          //   itemBuilder: (context, index) {
          //     final request = controller.leaveRequests[index];

          //     return ListTile(
          //       title: Text(request.subject ?? ""),
          //       subtitle: Text(request.reason ?? ""),
          //     );
          //   },
          // );
          return ListView.builder(
  itemCount: controller.leaveRequests.length,
  itemBuilder: (context, index) {
    final request = controller.leaveRequests[index];

    Color statusColor;
    IconData statusIcon;

    if (request.status?.toLowerCase() == "approved") {
      statusColor = Colors.green;
      statusIcon = Icons.description;
    } else if (request.status?.toLowerCase() == "rejected") {
      statusColor = Colors.red;
      statusIcon = Icons.disabled_by_default;
    } else {
      statusColor = Colors.orange;
      statusIcon = Icons.pending_actions;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Date and Status Icon
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F1F5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    "${controller.formatDate(request.dateFrom)} - ${controller.formatDate(request.dateTo)}",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),

              const Gap(10),

              Icon(
                statusIcon,
                color: statusColor,
                size: 23,
              ),
            ],
          ),

          const Gap(12),

          // Subject
          Text(
            request.subject ?? "",
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),

          const Gap(3),

          // Reason
          Text(
            request.reason ?? "",
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  },
);
        }),
      ),

      // Add Leave Request Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: Color(0xFF35419B),
        foregroundColor: Colors.white,
        shape: CircleBorder(),
        onPressed: () {
          Get.toNamed(AppRoutes.applyLeave);
        },
        child: Icon(Icons.add, size: 30),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: BottomNavBar(currentIndex: 2),
    );
  }
}
