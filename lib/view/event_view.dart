
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class EventsView extends StatefulWidget {
  const EventsView({super.key});

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  final Color primaryColor = const Color(0xFF35419B);

  DateTime focusedMonth = DateTime.now();
  DateTime selectedDate = DateTime(2026, 12, 25);

  final Map<String, List<String>> events = {
    '2026-12-25': [
      'World International ...',
      'Christmas Day',
    ],
  };

  final List<String> months = [
    'January', 'February', 'March', 'April',
    'May', 'June', 'July', 'August',
    'September', 'October', 'November', 'December'
  ];

  String dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void changeMonth(int value) {
    setState(() {
      focusedMonth = DateTime(
        focusedMonth.year,
        focusedMonth.month + value,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(
      focusedMonth.year,
      focusedMonth.month,
      1,
    );

    // Calendar starts from Sunday.
    final startingDay = firstDay.subtract(
      Duration(days: firstDay.weekday % 7),
    );

    final selectedEvents = events[dateKey(selectedDate)] ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),

      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(75),
        child: AppBar(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: const Text(
            'Events',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 19),
            onPressed: () => Get.back(),
          ),
        ),
      ),

      body: Column(
        children: [
          const Gap(22),

          // Month and navigation arrows
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${months[focusedMonth.month - 1]} ${focusedMonth.year}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF777F91),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => changeMonth(-1),
                  icon: const Icon(
                    Icons.chevron_left,
                    color: Color(0xFFBFC3CC),
                  ),
                ),
                IconButton(
                  onPressed: () => changeMonth(1),
                  icon: const Icon(
                    Icons.chevron_right,
                    color: Color(0xFFBFC3CC),
                  ),
                ),
              ],
            ),
          ),

          const Gap(12),

          // Weekday names
           Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Row(
  children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((day) {
    return Expanded(
      child: Center(
        child: Text(
          day,
          style: const TextStyle(
            color: Color(0xFFADB2BC),
            fontSize: 14,
          ),
        ),
      ),
    );
  }).toList(),
),
          ),

          const Gap(14),

          // Calendar dates
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 42,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 2,
                childAspectRatio: 1.35,
              ),
              itemBuilder: (context, index) {
                final date = startingDay.add(
                  Duration(days: index),
                );

                final isCurrentMonth =
                    date.month == focusedMonth.month;

                final isSelected =
                    dateKey(date) == dateKey(selectedDate);

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedDate = date;
                      if (!isCurrentMonth) {
                        focusedMonth = DateTime(
                          date.year,
                          date.month,
                        );
                      }
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? primaryColor
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected
                              ? Colors.white
                              : isCurrentMonth
                                  ? const Color(0xFF7D8495)
                                  : const Color(0xFFDADCE1),
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const Gap(22),

          const Divider(
            color: Color(0xFFEAEAEA),
            indent: 16,
            endIndent: 16,
          ),

          const Gap(10),

          // Events list
          Expanded(
            child: selectedEvents.isEmpty
                ? const Center(
                    child: Text(
                      'No events for this date',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 5,
                    ),
                    itemCount: selectedEvents.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 21,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                selectedEvents[index],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const Gap(10),
                            Text(
                              '${months[selectedDate.month - 1].substring(0, 3).toUpperCase()} ${selectedDate.day}',
                              style: const TextStyle(
                                color: Color(0xFF8990A1),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
