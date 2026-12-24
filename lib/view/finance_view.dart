
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vidya_app/controller/finance_controller.dart';
import 'package:vidya_app/routes/app_color.dart';
import 'package:vidya_app/view/bank_detais_view.dart';
import 'package:vidya_app/view/finance_transaction_view.dart';


class FinanceView extends GetView<FinanceController> {
  const FinanceView({super.key});

  static const Color primary = Color(0xFF354394);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      
       appBar: AppBar(
        toolbarHeight: 70,
          backgroundColor:AppColor.primaryColor,
          foregroundColor: Colors.white,
         
         title: const Text('Finance'),
        centerTitle: true,

        leading: IconButton(
          onPressed: () {
            Get.offAllNamed('/dashboard');
          },
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _previousDuesCard(),

                  const SizedBox(height: 20),

                  if (controller.transactions.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'No transactions available.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ...controller.transactions.map((item) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['date'] ?? '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),

                          _transactionCard(item),

                          const SizedBox(height: 22),
                        ],
                      );
                    }),
                ],
              );
            }),
          ),
          

          // Bank Details navigation
          InkWell(
  onTap: () {
    Get.to(() => const BankDetailsView());
  },
  child: Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 22,
    ),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(22),
      ),
    ),
    child: Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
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
              width: 97,
              color: const Color(0xFF35419B),
            ),
          ],
        ),
        const Spacer(),
        const Icon(Icons.keyboard_arrow_up),
      ],
    ),
  ),
),
        ],
      ),
    );
  }

  Widget _previousDuesCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEEF4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Text(
            'Previous Dues',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Rs. ${controller.previousDues.value.toStringAsFixed(0)}',
                style: const TextStyle(color: Colors.grey),
              ),
              Text(
                'Balance : Rs. ${controller.previousDuesBalance.value.toStringAsFixed(0)}',
                style: const TextStyle(color: primary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _transactionCard(Map<String, dynamic> item) {
    final isReceipt = item['type'] == 'Receipt';
    final amount = (item['amount'] as num?)?.toDouble() ?? 0;
    final balance = (item['balance'] as num?)?.toDouble() ?? 0;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        Get.to(
          () => FinanceTransactionDetailView(transaction: item),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['number'] ?? '',
                    style: const TextStyle(
                      color: primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item['type'] ?? '',
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Rs. ${amount.abs().toStringAsFixed(0)}',
                  style: TextStyle(
                    color: isReceipt
                        ? Colors.teal
                        : Colors.grey,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Balance : Rs. ${balance.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: primary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
