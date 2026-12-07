import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/attendance_controller.dart';
import 'package:vidya_app/model/academics_model/attendance_model.dart';

class AttendanceView extends StatefulWidget {
  const AttendanceView({super.key});

  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  static const Color _primaryBlue = Color(0xFF35419B);
  static const Color _absentPink = Color(0xFFF50057);
  static const Color _bgGrey = Color(0xFFF7F7FA);
  static const Color _pillLavender = Color(0xFFECEEF8);

  late final AttendanceController controller;
  bool _initialFetchDone = false;

  @override
  void initState() {
    super.initState();
    controller = Get.isRegistered<AttendanceController>()
        ? Get.find<AttendanceController>()
        : Get.put(AttendanceController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAttendance();
    });
  }

  Future<void> _loadAttendance() async {
    await controller.fetchAttendance();
    if (mounted && !_initialFetchDone) {
      setState(() {
        _initialFetchDone = true;
      });
    }
  }

  String _formatMonthTitle(AttendanceModel item) {
    final month = item.month;
    final year = item.year;

    if (item.monthLabel != null && item.monthLabel!.trim().isNotEmpty) {
      return year != null ? '${item.monthLabel} $year' : item.monthLabel!;
    }

    if (month == null || month < 1 || month > 12) {
      return year != null ? 'Year $year' : 'Month';
    }

    const bsMonths = [
      'Baisakh',
      'Jestha',
      'Ashadh',
      'Shrawan',
      'Bhadra',
      'Ashwin',
      'Kartik',
      'Mangsir',
      'Poush',
      'Magh',
      'Falgun',
      'Chaitra',
    ];
    const adMonths = [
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

    final isBs = year != null && year >= 2070;
    final name = isBs ? bsMonths[month - 1] : adMonths[month - 1];
    return year != null ? '$name $year' : name;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgGrey,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 95,
              width: double.infinity,
              color: _primaryBlue,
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
                        "Attendance",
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

            // Body
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value ||
                    (!_initialFetchDone && controller.attendanceList.isEmpty)) {
                  return const Center(
                    child: CircularProgressIndicator(color: _primaryBlue),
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
                            onPressed: _loadAttendance,
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (controller.attendanceList.isEmpty) {
                  return RefreshIndicator(
                    color: _primaryBlue,
                    onRefresh: _loadAttendance,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 200),
                        Center(child: Text("No attendance records found")),
                      ],
                    ),
                  );
                }

                final isYearly = controller.selectedTab.value == 1;
                final presentPercent = controller.activeAttendancePercent;
                final presentRatio = controller.activePresentRatio;

                return Column(
                  children: [
                    // Monthly / Yearly Toggle Bar
                    Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _tabButton(
                              label: "Monthly",
                              isSelected: !isYearly,
                              onTap: () => controller.selectTab(0),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _tabButton(
                              label: "Yearly",
                              isSelected: isYearly,
                              onTap: () => controller.selectTab(1),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Scrollable Content
                    Expanded(
                      child: RefreshIndicator(
                        color: _primaryBlue,
                        onRefresh: _loadAttendance,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(14, 16, 14, 24),
                          child: Column(
                            children: [
                              // Main Chart Card
                              Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFE5E7EB),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 34,
                                      ),
                                      child: SizedBox(
                                        width: 220,
                                        height: 210,
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            CustomPaint(
                                              size: const Size(210, 210),
                                              painter: _AttendanceArcPainter(
                                                presentRatio: presentRatio,
                                                hasData: (controller
                                                            .activePresent +
                                                        controller
                                                            .activeAbsent) >
                                                    0,
                                              ),
                                            ),
                                            Container(
                                              width: 108,
                                              height: 108,
                                              decoration: const BoxDecoration(
                                                color: _pillLavender,
                                                shape: BoxShape.circle,
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                "${presentPercent.toStringAsFixed(1)}%",
                                                style: const TextStyle(
                                                  color: _primaryBlue,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),

                                    const Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFEEEEEE),
                                    ),

                                    // Present / Absent Legend
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                        horizontal: 24,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          _legendItem(
                                            color: _primaryBlue,
                                            label: "Present",
                                          ),
                                          _legendItem(
                                            color: _absentPink,
                                            label: "Absent",
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 22),

                              // Bottom Summary Section
                              if (isYearly)
                                _buildSummaryRow(
                                  percent: controller.yearlyOverallPercent,
                                  presentDays: controller.totalPresentYearly,
                                  absentDays: controller.totalAbsentYearly,
                                  title: "All",
                                  subtitle1:
                                      "Total Leave Days: ${controller.totalLeaveYearly}",
                                  subtitle2:
                                      "Total Holidays: ${controller.totalHolidaysYearly}",
                                )
                              else
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: controller.attendanceList.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final item =
                                        controller.attendanceList[index];
                                    final isSelected =
                                        controller.selectedMonthIndex.value ==
                                            index;
                                    return InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () =>
                                          controller.selectMonth(index),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? _pillLavender.withValues(
                                                  alpha: 0.6,
                                                )
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: _buildSummaryRow(
                                          percent:
                                              controller.percentForRecord(item),
                                          presentDays: item.totalPresent ?? 0,
                                          absentDays: item.totalAbsent ?? 0,
                                          title: _formatMonthTitle(item),
                                          subtitle1:
                                              "Total Days: ${item.totalDays ?? ((item.totalPresent ?? 0) + (item.totalAbsent ?? 0))}",
                                          subtitle2: (item.totalLeave != null ||
                                                  item.totalHolidays != null)
                                              ? "Leave: ${item.totalLeave ?? 0}  •  Holidays: ${item.totalHolidays ?? 0}"
                                              : null,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? _pillLavender : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? _primaryBlue : Colors.grey,
            fontSize: 15,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _legendItem({required Color color, required String label}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow({
    required double percent,
    required int presentDays,
    required int absentDays,
    required String title,
    required String subtitle1,
    String? subtitle2,
  }) {
    final total = presentDays + absentDays;
    final ratio = total > 0 ? (presentDays / total).clamp(0.0, 1.0) : 0.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 54,
          height: 54,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(54, 54),
                painter: _MiniAttendanceRingPainter(
                  presentRatio: ratio,
                  hasData: total > 0,
                ),
              ),
              Text(
                "${percent.toStringAsFixed(1)}%",
                style: const TextStyle(
                  color: _primaryBlue,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle1,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: Colors.black87,
                ),
              ),
              if (subtitle2 != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle2,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Colors.black87,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _daysStat(color: _primaryBlue, days: presentDays),
            const SizedBox(width: 10),
            _daysStat(color: _absentPink, days: absentDays),
          ],
        ),
      ],
    );
  }

  Widget _daysStat({required Color color, required int days}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          "$days Days",
          style: const TextStyle(
            fontSize: 11,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _AttendanceArcPainter extends CustomPainter {
  _AttendanceArcPainter({
    required this.presentRatio,
    required this.hasData,
  });

  final double presentRatio;
  final bool hasData;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 16;
    final rect = Rect.fromCircle(center: center, radius: radius);

    const startAngle = 3 * math.pi / 4; // 135 deg (bottom-left)
    const totalSweep = 3 * math.pi / 2; // 270 deg (to bottom-right)

    if (!hasData) {
      final trackPaint = Paint()
        ..color = const Color(0xFFE5E7EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, totalSweep, false, trackPaint);
      return;
    }

    final presentSweep = totalSweep * presentRatio;
    final absentSweep = totalSweep - presentSweep;

    if (absentSweep > 0.001) {
      final absentPaint = Paint()
        ..color = const Color(0xFFF50057)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        startAngle + presentSweep,
        absentSweep,
        false,
        absentPaint,
      );
    }

    if (presentSweep > 0.001) {
      final presentPaint = Paint()
        ..color = const Color(0xFF35419B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        startAngle,
        presentSweep,
        false,
        presentPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AttendanceArcPainter oldDelegate) {
    return oldDelegate.presentRatio != presentRatio ||
        oldDelegate.hasData != hasData;
  }
}

class _MiniAttendanceRingPainter extends CustomPainter {
  _MiniAttendanceRingPainter({
    required this.presentRatio,
    required this.hasData,
  });

  final double presentRatio;
  final bool hasData;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (!hasData) {
      final trackPaint = Paint()
        ..color = const Color(0xFFE5E7EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);
      return;
    }

    const totalSweep = 2 * math.pi;
    const startAngle = math.pi / 4;
    final presentSweep = totalSweep * presentRatio;
    final absentSweep = totalSweep - presentSweep;

    if (absentSweep > 0.001) {
      final absentPaint = Paint()
        ..color = const Color(0xFFF50057)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2;
      canvas.drawArc(
        rect,
        startAngle + presentSweep,
        absentSweep,
        false,
        absentPaint,
      );
    }

    if (presentSweep > 0.001) {
      final presentPaint = Paint()
        ..color = const Color(0xFF35419B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2;
      canvas.drawArc(
        rect,
        startAngle,
        presentSweep,
        false,
        presentPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniAttendanceRingPainter oldDelegate) {
    return oldDelegate.presentRatio != presentRatio ||
        oldDelegate.hasData != hasData;
  }
}
