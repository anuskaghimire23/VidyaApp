
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/appointment_controller.dart';

class MyAppointmentsView extends GetView<AppointmentController> {
  const MyAppointmentsView({super.key});

  static const Color primaryColor = Color(0xFF35419B);

  @override
  Widget build(BuildContext context) {
    if (controller.myAppointments.isEmpty &&
        !controller.isLoading.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchMyAppointments();
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        title: const Text('My Appointment Requests'),
        backgroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value &&
            controller.myAppointments.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.myAppointments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.event_busy,
                  size: 55,
                  color: Colors.grey,
                ),
                const SizedBox(height: 12),
                const Text('No appointment requests found'),
                TextButton(
                  onPressed: controller.fetchMyAppointments,
                  child: const Text('Refresh'),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchMyAppointments,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.myAppointments.length,
            itemBuilder: (context, index) {
              final appointment =
                  controller.myAppointments[index];

              final status =
                  (appointment.statusLabel ?? appointment.status ?? 'Pending');

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              appointment.staff?.name ?? 'Staff',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          _statusBadge(status),
                        ],
                      ),

                      const SizedBox(height: 12),

                      _detailRow(
                        Icons.calendar_today,
                        appointment.dateLabel ??
                            appointment.date ??
                            'Date not available',
                      ),

                      const SizedBox(height: 8),

                      _detailRow(
                        Icons.subject,
                        appointment.purpose ?? 'No purpose provided',
                      ),

                      const SizedBox(height: 12),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: appointment.id == null
                              ? null
                              : () async {
                                  await controller
                                      .fetchAppointmentDetails(
                                    appointment.id!,
                                  );

                                  final details =
                                      controller.selectedAppointment.value;

                                  if (details != null) {
                                    Get.dialog(
                                      AlertDialog(
                                        title: const Text(
                                          'Appointment Details',
                                        ),
                                        content: Text(
                                          'Staff: ${details.staff?.name ?? 'N/A'}\n'
                                          'Date: ${details.dateLabel ?? details.date ?? 'N/A'}\n'
                                          'Purpose: ${details.purpose ?? 'N/A'}\n'
                                          'Status: ${details.statusLabel ?? details.status ?? 'N/A'}\n'
                                          'Note: ${details.note ?? details.declinedReason ?? 'N/A'}',
                                        ),
                                      ),
                                    );
                                  }
                                },
                          child: const Text(
                            'View Details',
                            style: TextStyle(color: primaryColor),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 17, color: Colors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _statusBadge(String status) {
    final normalized = status.toLowerCase();

    final color = normalized.contains('approved')
        ? Colors.green
        : normalized.contains('declined')
            ? Colors.red
            : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
