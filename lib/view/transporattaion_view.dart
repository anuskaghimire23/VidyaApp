import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TransportationView extends StatelessWidget {
  const TransportationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),

      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              height: 108,
              color: const Color(0xFF354494),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () {
                      Get.back();
                    },
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  ),

                  const Expanded(
                    child: Center(
                      child: Text(
                        'Transportation',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Screen Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Driver Card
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

                          _buildInfoRow('Name', 'SHYAM MAHARJAN'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Helper Card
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

                          _buildInfoRow('Name', 'RAJU SANJEL'),

                          const SizedBox(height: 16),

                          _buildInfoRow('Phone Number', '9841675286'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Route Details Card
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

                          const SizedBox(height: 18),

                          // Table Header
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

                          const SizedBox(height: 14),

                          _buildRouteRow('Koteshwor', '8:20 AM', '5:20 PM'),

                          const SizedBox(height: 14),

                          _buildRouteRow('Balkumari', '8:30 AM', '5:10 PM'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Track Live Location
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),

                      decoration: BoxDecoration(
                        color: const Color(0xFFECECF3),
                        borderRadius: BorderRadius.circular(55),
                      ),

                      child: Row(
                        children: [
                          Container(
                            height: 56,
                            width: 56,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF354494),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.map,
                              color: Color(0xFF354494),
                              size: 26,
                            ),
                          ),

                          const SizedBox(width: 18),

                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Track Live Location',
                                  style: TextStyle(
                                    color: Color(0xFF354494),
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Common Card Design
  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),

      child: child,
    );
  }

  // Name and Value Row
  Widget _buildInfoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),

        Text(value, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  // Route Table Row
  Widget _buildRouteRow(String busStop, String pickupTime, String dropTime) {
    return Row(
      children: [
        Expanded(
          child: Text(
            busStop,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),

        Expanded(
          child: Text(
            pickupTime,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14),
          ),
        ),

        Expanded(
          child: Text(
            dropTime,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}
