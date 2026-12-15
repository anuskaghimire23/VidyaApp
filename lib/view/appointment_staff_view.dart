
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/appointment_controller.dart';

class AppointmentStaffView extends GetView<AppointmentController> {
  const AppointmentStaffView({super.key});

  static const Color primaryColor = Color(0xFF35419B);
  static const Color backgroundColor = Color(0xFFF7F7FA);

  String formatDate(DateTime date) {
    final localDate = date.toLocal();

    return '${localDate.year}-'
        '${localDate.month.toString().padLeft(2, '0')}-'
        '${localDate.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (controller.staffList.isEmpty && !controller.isLoading.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.fetchStaff();
      });
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        toolbarHeight: 100,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        title: const Text('Book Appointment'),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Get.offAllNamed('/dashboard');
          },
          icon: const Icon(Icons.arrow_back_ios),
        ),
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

        final selectedStaff = controller.selectedStaff.value;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // SELECT STAFF
            const Text(
              'Select Staff',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: selectedStaff?.id,
                  hint: const Text('Choose staff member'),
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: primaryColor,
                  ),
                  items: controller.staffList
                      .where((member) => member.id != null)
                      .map((member) {
                    return DropdownMenuItem<int>(
                      value: member.id!,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 17,
                            backgroundColor:
                                primaryColor.withOpacity(0.1),
                            child: const Icon(
                              Icons.person,
                              color: primaryColor,
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member.name ?? 'Staff',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  member.role ?? '',
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (id) {
                    if (id == null) return;

                    final member = controller.staffList.firstWhere(
                      (staff) => staff.id == id,
                    );

                    controller.selectStaff(member);
                  },
                ),
              ),
            ),

            // AVAILABILITY SECTION
            if (selectedStaff != null) ...[
              const SizedBox(height: 24),

              if (controller.isAvailabilityLoading.value)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),

              if (!controller.isAvailabilityLoading.value &&
                  controller.availability.value != null) ...[
                // APPOINTMENT DATE
                const Text(
                  'Select Appointment Date',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Available dates for the next 10 days',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 14),

                if (controller.availableDays.isEmpty)
                  const Text(
                    'No appointment dates available in the next 10 days.',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    itemCount: controller.availableDays.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.35,
                    ),
                    itemBuilder: (context, index) {
                      final day = controller.availableDays[index];

                      final date = day.date == null
                          ? ''
                          : formatDate(day.date!);

                      final isSelected =
                          controller.selectedDate.value == date;

                      final isSelectable =
                          controller.isDaySelectable(day);

                      return InkWell(
                        onTap: isSelectable
                            ? () => controller.selectDate(date)
                            : null,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : Colors.white,
                            borderRadius:
                                BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      day.day ?? '',
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                        color: isSelected
                                            ? Colors.white
                                            : isSelectable
                                                ? Colors.black
                                                : Colors.grey,
                                      ),
                                    ),
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.check_circle,
                                      size: 15,
                                      color: Colors.white,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                day.date == null
                                    ? ''
                                    : '${day.date!.day}/${day.date!.month}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isSelected
                                      ? Colors.white
                                      : isSelectable
                                          ? Colors.black87
                                          : Colors.grey,
                                ),
                              ),
                              if (!isSelectable)
                                const Text(
                                  'Unavailable',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 14),

                // SELECTED DATE DISPLAY
                if (controller.selectedDate.value.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.event_available,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Selected date: ${controller.selectedDate.value}',
                            style: const TextStyle(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 24),

                // TIME SLOTS
                if (controller.needsSlot) ...[
                  const Text(
                    'Preferred Time Slot',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Choose your preferred meeting time.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (controller.selectedDate.value.isEmpty)
                    const Text(
                      'Please select a date first.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else if (controller.availableSlots.isEmpty)
                    const Text(
                      'No available time slots for this date.',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: controller.availableSlots.map((slot) {
                        final isSelected =
                            controller.selectedSlot.value ==
                                slot.start;

                        return ChoiceChip(
                          label: Text(slot.label ?? ''),
                          selected: isSelected,
                          selectedColor: primaryColor,
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                          onSelected: (_) {
                            controller.selectSlot(
                              slot.start ?? '',
                            );
                          },
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 24),
                ],

                // NO TIME SLOT REQUIRED
                if (!controller.needsSlot) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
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

                // PURPOSE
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
                      borderSide:
                          BorderSide(color: Colors.grey.shade300),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // SUBMIT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: controller.isBooking.value
                        ? null
                        : controller.bookAppointment,
                    style: FilledButton.styleFrom(
                      backgroundColor: primaryColor,
                      disabledBackgroundColor:
                          primaryColor.withOpacity(0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isBooking.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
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

                const SizedBox(height: 20),
              ],

              // AVAILABILITY ERROR
              if (!controller.isAvailabilityLoading.value &&
                  controller.availability.value == null)
                const Text(
                  'Unable to load availability. Please try again.',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
            ],
          ],
        );
      }),
    );
  }
}
