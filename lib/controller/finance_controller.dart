
import 'package:get/get.dart';
import 'package:vidya_app/service/finance_service.dart';


class FinanceController extends GetxController {
  final FinanceService service;

  FinanceController({required this.service});

  final bankDetails = <Map<String, dynamic>>[].obs;
  final isLoadingBanks = false.obs;
  final bankError = ''.obs;

  final previousDues = 0.0.obs;
  final previousDuesBalance = 0.0.obs;
  final transactions = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchBankDetails();
  }

  Future<void> fetchBankDetails() async {
    try {
      isLoadingBanks.value = true;
      bankError.value = '';

      final result = await service.fetchBankDetails();

      bankDetails.assignAll(
        result.map((item) => Map<String, dynamic>.from(item)).toList(),
      );
    } catch (e) {
      bankError.value = 'Unable to load bank details.';
    } finally {
      isLoadingBanks.value = false;
    }
  }
}
