import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/academics_model/assignmnet_model.dart';

class AssignmentViewDetail extends StatelessWidget {
  const AssignmentViewDetail({super.key});

  @override
  Widget build(BuildContext context) {
    final AssignmentModel assignment =
        Get.arguments as AssignmentModel;

    final subjectName =
        assignment.subject?.name ?? 'Unknown Subject';

    final teacherName =
        '${assignment.creator?.firstName ?? ''} '
        '${assignment.creator?.lastName ?? ''}'.trim();

    final dueDate = assignment.duedate;

    final today = DateTime.now();

    final isOverdue = dueDate != null &&
        DateTime(dueDate.year, dueDate.month, dueDate.day)
            .isBefore(DateTime(today.year, today.month, today.day));

    final status = isOverdue ? 'Overdue' : 'Pending';

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 80,
              width: double.infinity,
              color: const Color(0xFF35419B),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Assignment Details',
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

            // Detail Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Assignment Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  subjectName,
                                  style: const TextStyle(
                                    color: Color(0xFF35419B),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isOverdue
                                      ? const Color(0xFFFFE5E5)
                                      : const Color(0xFFFFF3CC),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: isOverdue
                                        ? Colors.red
                                        : Colors.orange.shade800,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          Text(
                            assignment.title ?? 'Untitled Assignment',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF20232B),
                            ),
                          ),

                          const SizedBox(height: 12),

                          if (assignment.point != null)
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_outline,
                                  color: Color(0xFF35419B),
                                  size: 19,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${assignment.point} Points',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Assignment Instructions
                    const Text(
                      'Assignment Questions / Instructions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF20232B),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        (assignment.instruction ?? '').trim().isEmpty
                            ? 'No instructions available.'
                            : assignment.instruction!.trim(),
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.8,
                          color: Color(0xFF343A40),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Assignment Information
                    const Text(
                      'Assignment Information',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF20232B),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          detailRow(
                            Icons.menu_book_outlined,
                            'Subject',
                            subjectName,
                          ),

                          detailRow(
                            Icons.person_outline,
                            'Assigned By',
                            teacherName.isEmpty
                                ? 'Not specified'
                                : teacherName,
                          ),

                          detailRow(
                            Icons.calendar_month_outlined,
                            'Due Date',
                            formatDate(dueDate),
                          ),

                          detailRow(
                            Icons.star_outline,
                            'Total Points',
                            assignment.point?.toString() ?? 'Not specified',
                          ),

                          detailRow(
                            Icons.assignment_outlined,
                            'Assignment Title',
                            assignment.title ?? 'Not specified',
                            showDivider: false,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Attached Files
                    const Text(
                      'Attached Files',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF20232B),
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (assignment.files.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'No attached files available.',
                          style: TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      ...assignment.files.map((file) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.insert_drive_file_outlined,
                                color: Color(0xFF35419B),
                                size: 25,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  file.split('/').last,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Reusable Detail Row
  Widget detailRow(
    IconData icon,
    String title,
    String value, {
    bool showDivider = true,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF35419B),
                size: 21,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF20232B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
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
}
