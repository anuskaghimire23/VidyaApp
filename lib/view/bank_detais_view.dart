import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/finance_controller.dart';

class BankDetailsView extends GetView<FinanceController> {
  const BankDetailsView({super.key});

  static const Color primary = Color(0xFF354394);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Finance'),
      ),
      body: Obx(() {
        if (controller.isLoadingBanks.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.bankError.value.isNotEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(controller.bankError.value),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: controller.fetchBankDetails,
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (controller.bankDetails.isEmpty) {
          return const Center(child: Text('No bank details available.'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // const Text(
                //   'Bank Details',
                //   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                // ),
                Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const Text(
      'Bank Details',
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
    const SizedBox(height: 4),
    Container(
      height: 3,
      width: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF354394),
        borderRadius: BorderRadius.circular(5),
      ),
    ),
  ],
),
                GestureDetector(
                  onTap: () {
                    Get.back();
                  },
                  child: const Icon(
                    Icons.keyboard_arrow_down,
                    size: 28,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            // const Divider(),
Gap(25),
            ...controller.bankDetails.asMap().entries.map((entry) {
              final index = entry.key;
              final bank = entry.value;

              return _bankCard(index + 1, bank);
            }),

            _instructionsCard(),

            const SizedBox(height: 20),
          ],
        );
      }),
    );
  }

  Widget _bankCard(int index, Map<String, dynamic> bank) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$index. ${bank['bank_name'] ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          _detailLine('A/C Name', bank['account_name']),
          _detailLine('A/C Number', bank['account_number']),
          _detailLine('Branch', bank['branch']),
        ],
      ),
    );
  }

  Widget _detailLine(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Text(
        '$label: ${value ?? '-'}',
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _instructionsCard() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '3. Payment Instructions',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),

          ...controller.bankDetails.asMap().entries.map((entry) {
            final bank = entry.value;
            final instructions = bank['instructions']?.toString() ?? '';

            if (instructions.isEmpty) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(instructions, style: const TextStyle(fontSize: 12)),
            );
          }),

          const Text(
            '4. QR Payment',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          ...controller.bankDetails.map((bank) {
            final qrUrl = bank['qr_url']?.toString();

            if (qrUrl == null || qrUrl.isEmpty) {
              return const SizedBox.shrink();
            }

            return Center(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Image.network(
                  qrUrl,
                  width: 180,
                  height: 180,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) {
                    return const Text('Unable to load QR code');
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
