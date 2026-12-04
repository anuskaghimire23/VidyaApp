import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/leave_req-controller.dart';

import 'package:vidya_app/routes/app_routes.dart';
import 'package:vidya_app/widgets/bottom_nav_bar_widgets.dart';

class LeaveRequestView extends GetView<LeaveRequestController> {
  const LeaveRequestView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F7F7),

      appBar: AppBar(
        backgroundColor: const Color(0xFF35419B),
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
        padding: EdgeInsets.all(16),
        child: Obx(() {
          if (controller.leaveRequests.isEmpty) {
            return Center(
              child: Text(
                "No Leave Requests Yet",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            );
          }

          return ListView.builder(
            itemCount: controller.leaveRequests.length,
            itemBuilder: (context, index) {
              var request = controller.leaveRequests[index];

              return Container(
                margin: EdgeInsets.only(bottom: 15),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date and Status
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Color(0xFFF0F1F5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "${controller.formatDate(request.fromDate)} - ${controller.formatDate(request.toDate)}",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),

                        Gap(10),

                        Icon(
                          Icons.pending_actions,
                          color: Colors.orange,
                          size: 23,
                        ),
                      ],
                    ),

                    Gap(12),

                    // Subject
                    Text(
                      request.subject,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Gap(3),

                    // Reason
                    Text(
                      request.reason,
                      style: TextStyle(fontSize: 12, color: Colors.grey),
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
