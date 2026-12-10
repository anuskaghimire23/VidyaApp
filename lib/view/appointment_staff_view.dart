
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/appointment_controller.dart';

class AppointmentStaffView extends GetView<AppointmentController> {
  const AppointmentStaffView({super.key});

  static const Color primaryColor = Color(0xFF35419B);
  static const Color backgroundColor = Color(0xFFF7F7FA);

  String formatDate(String date) {
    final parsedDate = DateTime.parse(date);

    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[parsedDate.month - 1]} '
        '${parsedDate.day}, ${parsedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    if (controller.staffList.isEmpty &&
        !controller.isLoading.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchStaff();
      });
    }

    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        title: const Text(
          'Book Appointment',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),

      body: Obx(() {
        if (controller.isLoading.value &&
            controller.staffList.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.staffList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('No staff available'),
                TextButton(
                  onPressed: controller.fetchStaff,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // 1. SELECT STAFF

            const Text(
              'Select Staff',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ...controller.staffList.map((member) {
              final selected =
                  controller.selectedStaff.value?.id == member.id;

              return Card(
                color: Colors.white,
                elevation: 1,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        primaryColor.withOpacity(0.1),
                    child: const Icon(
                      Icons.person,
                      color: primaryColor,
                    ),
                  ),

                  title: Text(
                    member.name ?? 'Staff',
                  ),

                  subtitle: Text(
                    member.role ?? '',
                  ),

                  trailing: Icon(
                    selected
                        ? Icons.check_circle
                        : Icons.arrow_forward_ios,
                    color: selected
                        ? primaryColor
                        : Colors.grey,
                    size: 20,
                  ),

                  onTap: () {
                    controller.selectStaff(member);
                  },
                ),
              );
            }),

            // REMAINING FIELDS AFTER STAFF SELECTION

            if (controller.selectedStaff.value != null) ...[

              const SizedBox(height: 24),

              // AVAILABILITY LOADING

              if (controller.isAvailabilityLoading.value)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),

              if (!controller.isAvailabilityLoading.value &&
                  controller.availability.value != null) ...[

                // 2. SELECT DATE

                const Text(
                  'Select Appointment Date',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                Builder(
                  builder: (context) {
                    final availableDays =
                        controller.availableDays
                            .where(controller.isDaySelectable)
                            .toList();

                    return InkWell(
                      onTap: availableDays.isEmpty
                          ? null
                          : () async {
                              final currentDate =
                                  controller.selectedDate.value;

                              final initialDate =
                                  currentDate.isNotEmpty
                                      ? DateTime.parse(currentDate)
                                      : availableDays.first.date!;

                              final pickedDate =
                                  await showDatePicker(
                                context: context,

                                initialDate: initialDate,

                                firstDate: availableDays.first.date!,

                                lastDate: availableDays.last.date!,

                                selectableDayPredicate: (date) {
                                  return availableDays.any((day) {
                                    return day.date != null &&
                                        DateUtils.isSameDay(
                                          day.date!,
                                          date,
                                        );
                                  });
                                },

                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme:
                                          const ColorScheme.light(
                                        primary: primaryColor,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );

                              if (pickedDate != null) {
                                final formattedDate =
                                    '${pickedDate.year}-'
                                    '${pickedDate.month.toString().padLeft(2, '0')}-'
                                    '${pickedDate.day.toString().padLeft(2, '0')}';

                                controller.selectDate(formattedDate);
                              }
                            },

                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                        ),

                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: primaryColor,
                              size: 28,
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Text(
                                controller.selectedDate.value.isEmpty
                                    ? availableDays.isEmpty
                                        ? 'No available dates'
                                        : 'Choose appointment date'
                                    : formatDate(
                                        controller.selectedDate.value,
                                      ),

                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: controller.selectedDate.value.isEmpty
                                      ? Colors.grey
                                      : Colors.black,
                                ),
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
                  },
                ),

                const SizedBox(height: 24),

                // 3. TIME SLOT
                // ONLY FOR STAFF WITH needs_slot = true

                if (controller.needsSlot) ...[

                  const Text(
                    'Preferred Time Slot',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Choose your preferred meeting time.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 12),

                  if (controller.selectedDate.value.isEmpty)
                    const Text(
                      'Please select a date first.',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    )

                  else if (controller.availableSlots.isEmpty)
                    const Text(
                      'No available time slots for this date.',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    )

                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,

                      children: controller.availableSlots.map((slot) {
                        final selected =
                            controller.selectedSlot.value == slot.start;

                        return ChoiceChip(
                          label: Text(
                            slot.label ?? '',
                          ),

                          selected: selected,

                          selectedColor: primaryColor,

                          backgroundColor: Colors.white,

                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : Colors.black,

                            fontWeight: FontWeight.w500,
                          ),

                          onSelected: (_) {
                            controller.selectSlot(slot.start ?? '');
                          },
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 24),
                ],

                // TEACHER INFORMATION
                // NO TIME PICKER FOR TEACHERS

                if (!controller.needsSlot) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),

                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: primaryColor,
                        ),

                        SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            'No time selection is required. '
                            'The school reception will coordinate '
                            'the meeting time.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                ],

                // 4. PURPOSE

                const Text(
                  'Purpose of Appointment',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                TextField(
                  onChanged: (value) {
                    controller.purposeController.value = value;
                  },

                  maxLines: 3,

                  maxLength: 1000,

                  decoration: InputDecoration(
                    hintText:
                        'Explain why you want to meet the staff...',

                    filled: true,
                    fillColor: Colors.white,

                    contentPadding: const EdgeInsets.all(16),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),

                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.grey.shade300,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // 5. SUBMIT

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: FilledButton(
                    onPressed: controller.isBooking.value
                        ? null
                        : controller.bookAppointment,

                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),

                    child: controller.isBooking.value
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )

                        : const Text(
                            'Submit Appointment Request',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),

                const SizedBox(height: 12),

                // const Text(
                //   'Note: Your appointment is not confirmed until '
                //   'the staff approves your request.',

                //   textAlign: TextAlign.center,

                //   style: TextStyle(
                //     color: Colors.grey,
                //     fontSize: 12,
                //   ),
                // ),
              ],
            ],
          ],
        );
      }),
    );
  }
}
