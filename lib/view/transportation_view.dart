import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import 'package:vidya_app/controller/transporatation_controller.dart';
import 'package:vidya_app/model/bus_route_model.dart';

class TransportationView extends StatelessWidget {
  const TransportationView({super.key});

  static const Color primaryBlue = Color(0xFF354494);
  static const Color background = Color(0xFFF8F8F8);

  @override
  Widget build(BuildContext context) {
    final TransportationController controller =
        Get.isRegistered<TransportationController>()
        ? Get.find<TransportationController>()
        : Get.put(TransportationController());

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 90,
              color: primaryBlue,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white,size: 20),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Transportation',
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

            // Dynamic Content
            Expanded(
              child: Obx(() {
                if (controller.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryBlue),
                  );
                }

                // API Error
                if (controller.errorMessage.value.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 45,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          controller.errorMessage.value,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 15),
                        TextButton(
                          onPressed: controller.refreshTransportation,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                // Check assignment
                if (!controller.isAssigned) {
                  return _buildNotAssigned(controller);
                }

                // Assigned UI
                final driver = controller.driver;
                final helper = controller.helper;

                return RefreshIndicator(
                  color: primaryBlue,
                  onRefresh: controller.refreshTransportation,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // DRIVER CARD
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Driver',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 18),
                              _buildInfoRow('Name', driver?.name),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // HELPER CARD
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Helper',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 18),
                              _buildInfoRow('Name', helper?.name),
                              const SizedBox(height: 16),
                              _buildInfoRow('Phone Number', helper?.contact),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // ROUTE DETAILS
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Route Details',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 22),

                              // TABLE HEADER
                              const Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Bus Stop',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Pickup Time',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Drop Time',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              if (controller.busRouteList.isEmpty)
                                const Text(
                                  'No route stops available',
                                  style: TextStyle(color: Colors.grey),
                                )
                              else
                                ...controller.busRouteList.map(
                                  (stop) => Padding(
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: _buildRouteRow(stop),
                                  ),
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        // TRACK LIVE LOCATION
                        GestureDetector(
                          // onTap: () {
                          //   Get.snackbar(
                          //     'Live Location',
                          //     'Live tracking API is not connected yet.',
                          //     snackPosition:
                          //         SnackPosition.BOTTOM,
                          //   );
                          // },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 22,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECECF3),
                              borderRadius: BorderRadius.circular(55),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: primaryBlue,
                                      width: 2,
                                    ),
                                  ),

                                  child: SvgPicture.asset(
                                    'assets/icons/location.svg',
                                    height: 15,
                                    width: 15,
                                    colorFilter: const ColorFilter.mode(
                                      primaryBlue,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 18),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Track Live Location',
                                        style: TextStyle(
                                          color: primaryBlue,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        'See where your kids reached.',
                                        style: TextStyle(
                                          color: Colors.blueGrey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // NO TRANSPORTATION ASSIGNED UI
  Widget _buildNotAssigned(TransportationController controller) {
    return RefreshIndicator(
      color: primaryBlue,
      onRefresh: controller.refreshTransportation,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 120),
          const Icon(
            Icons.directions_bus_outlined,
            size: 85,
            color: Color(0xFF354494),
          ),
          const SizedBox(height: 22),
          const Text(
            'No Transportation Assigned',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 35),
            child: Text(
              'You are not currently assigned to any bus route. ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.blueGrey,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }

  // COMMON CARD
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  // INFORMATION ROW
  Widget _buildInfoRow(String title, String? value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        Flexible(
          child: Text(
            value ?? '-',
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
          ),
        ),
      ],
    );
  }

  // ROUTE ROW
  Widget _buildRouteRow(BusRouteModel stop) {
    return Row(
      children: [
        Expanded(
          child: Text(
            stop.busStop,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(
          child: Text(
            _formatTime(stop.pickupTime),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
        ),
        Expanded(
          child: Text(
            _formatTime(stop.dropTime),
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  // FORMAT BACKEND TIME
  String _formatTime(String time) {
    try {
      final parts = time.split(':');

      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      final period = hour >= 12 ? 'PM' : 'AM';

      final formattedHour = hour % 12 == 0 ? 12 : hour % 12;

      return '${formattedHour.toString()}:'
          '${minute.toString().padLeft(2, '0')} $period';
    } catch (_) {
      return time;
    }
  }
}
