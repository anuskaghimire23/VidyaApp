import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/academics_controller.dart';


class SubjectsView extends StatefulWidget {
  const SubjectsView({super.key});

  @override
  State<SubjectsView> createState() => _SubjectsViewState();
}

class _SubjectsViewState extends State<SubjectsView> {
  late final AcademicsController controller;
  bool _initialFetchDone = false;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AcademicsController>()
        ? Get.find<AcademicsController>()
        : Get.put(AcademicsController(), permanent: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSubjects();
    });
  }

  Future<void> _loadSubjects() async {
    await controller.fetchSubjects();
    if (mounted && !_initialFetchDone) {
      setState(() {
        _initialFetchDone = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),

      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 95,
              width: double.infinity,
              color: const Color(0xFF35419B),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),

                  const Expanded(
                    child: Center(
                      child: Text(
                        "Subjects",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Subject List
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value ||
                    (!_initialFetchDone && controller.subjects.isEmpty)) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            controller.errorMessage.value,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _loadSubjects,
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (controller.subjects.isEmpty) {
                  return const Center(
                    child: Text("No subjects found"),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.fetchSubjects,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),

                    itemCount: controller.subjects.length,

                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 16);
                    },

                    itemBuilder: (context, index) {
                      final subject = controller.subjects[index];

                      final teacherName =
                          '${subject.firstName ?? ''} ${subject.lastName ?? ''}'
                              .trim();

                      return Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Column(
                          children: [
                            // Subject name and code
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    subject.name ?? 'N/A',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 8),

                                Text(
                                  subject.code ?? 'N/A',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Teacher and time
                            Row(
                              children: [
                                const Icon(
                                  Icons.school_outlined,
                                  size: 15,
                                  color: Color(0xFF35419B),
                                ),

                                const SizedBox(width: 7),

                                Expanded(
                                  child: Text(
                                    teacherName.isEmpty
                                        ? 'Teacher not assigned'
                                        : teacherName,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 5),

                                Text(
                                  '${formatTime(subject.startTime)} to ${formatTime(subject.endTime)}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // Convert API time into 9:00 AM format
  String formatTime(String? time) {
    if (time == null || time.isEmpty) {
      return 'N/A';
    }

    try {
      final value = time.trim();
      final parts = value.split(':');

      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1].substring(0, 2));

      final upperValue = value.toUpperCase();

      if (upperValue.contains('PM') && hour < 12) {
        hour += 12;
      } else if (upperValue.contains('AM') && hour == 12) {
        hour = 0;
      }

      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour % 12 == 0 ? 12 : hour % 12;

      return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
    } catch (e) {
      return time;
    }
  }
}