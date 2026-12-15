
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/assignment_controller.dart';
import 'package:vidya_app/model/academics_model/assignmnet_model.dart';


class AssignmentView extends GetView<AssignmentController> {
  const AssignmentView({super.key});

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
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Assignments',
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

            // Horizontal subject filters
            // const SizedBox(height: 20),

            // SizedBox(
            //   height: 48,
            //   child: Obx(() {
            //     final subjects = controller.subjectNames;

            //     return ListView.separated(
            //       scrollDirection: Axis.horizontal,
            //       padding: const EdgeInsets.symmetric(horizontal: 16),
            //       itemCount: subjects.length,
            //       separatorBuilder: (context, index) =>
            //           const SizedBox(width: 10),
            //       itemBuilder: (context, index) {
            //         final subject = subjects[index];

            //         final isSelected =
            //             controller.selectedSubject.value == subject;

            //         return GestureDetector(
            //           onTap: () {
            //             controller.selectSubject(subject);
            //           },
            //           child: Container(
            //             padding: const EdgeInsets.symmetric(
            //               horizontal: 18,
            //               vertical: 12,
            //             ),
            //             decoration: BoxDecoration(
            //               color: isSelected
            //                   ? const Color(0xFF35419B)
            //                   : Colors.white,
            //               borderRadius: BorderRadius.circular(25),
            //             ),
            //             alignment: Alignment.center,
            //             child: Text(
            //               subject,
            //               style: TextStyle(
            //                 fontSize: 13,
            //                 fontWeight: FontWeight.w600,
            //                 color: isSelected
            //                     ? Colors.white
            //                     : Colors.blueGrey,
            //               ),
            //             ),
            //           ),
            //         );
            //       },
            //     );
            //   }),
            // ),

            // const SizedBox(height: 12),

            // Horizontal subject filters
            const SizedBox(height: 20),

            SizedBox(
              height: 48,
              child: Obx(() {
                final subjects = controller.subjectNames;
                final selected = controller.selectedSubject.value;

                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: subjects.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final subject = subjects[index];

                    final isSelected = selected == subject;

                    return GestureDetector(
                      onTap: () {
                        controller.selectSubject(subject);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF35419B)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF35419B)
                                : Colors.grey.shade300,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          subject,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : Colors.blueGrey,
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            const SizedBox(height: 12),


            // Assignment list
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: controller.fetchAssignments,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final list = controller.filteredAssignments;

                if (list.isEmpty) {
                  return const Center(
                    child: Text('No assignments found'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: controller.fetchAssignments,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
                    itemCount: list.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final assignment = list[index];

                      return AssignmentCard(
                        assignment: assignment,
                        status: controller.assignmentStatus(assignment),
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
}

// Assignment card
class AssignmentCard extends StatelessWidget {
  final AssignmentModel assignment;
  final String status;

  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final subjectName = assignment.subject?.name ?? 'Unknown Subject';

    final teacherName =
        '${assignment.creator?.firstName ?? ''} '
        '${assignment.creator?.lastName ?? ''}'.trim();

    final statusColor = status == 'Overdue'
        ? const Color(0xFFE53935)
        : const Color(0xFFE69A00);

    final statusBackground = status == 'Overdue'
        ? const Color(0xFFFFE5E5)
        : const Color(0xFFFFF3CC);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subject and status
          Row(
            children: [
              Container(
                height: 9,
                width: 9,
                decoration: BoxDecoration(
                  color: subjectColor(subjectName),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),

              Expanded(
                child: Text(
                  subjectName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Assignment title
          Text(
            assignment.title ?? 'Untitled Assignment',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF20232B),
            ),
          ),

          const SizedBox(height: 12),
          const Divider(height: 1),

          const SizedBox(height: 12),

          // Due date and teacher
          Row(
            children: [
              const Icon(
                Icons.calendar_month,
                size: 17,
                color: Colors.blueGrey,
              ),
              const SizedBox(width: 5),

              Expanded(
                child: Text(
                  'Due: ${formatDate(assignment.duedate)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                  ),
                ),
              ),

              const Icon(
                Icons.school_outlined,
                size: 17,
                color: Color(0xFF35419B),
              ),
              const SizedBox(width: 5),

              Flexible(
                child: Text(
                  teacherName.isEmpty ? 'Not assigned' : teacherName,
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Not specified';

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Color subjectColor(String subject) {
    final colors = [
      const Color(0xFF448AFF),
      const Color(0xFF10B981),
      const Color(0xFF8B5CF6),
      const Color(0xFFF59E0B),
      const Color(0xFFEC4899),
    ];

    return colors[subject.hashCode.abs() % colors.length];
  }
}
