
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:vidya_app/model/transportation_model.dart';
import 'package:vidya_app/service/transportation_service.dart';

class TransportationController extends GetxController {
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  final Rxn<TransportationModel> transportation =
      Rxn<TransportationModel>();

  bool get isAssigned =>
      transportation.value?.isAssigned ?? false;

  @override
  void onInit() {
    super.onInit();
    fetchTransportation();
  }

  Future<void> fetchTransportation() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final responses = await Future.wait([
        TransportationService.getTransportStaff(),
        TransportationService.getBusRoute(),
      ]);

      final staffResponse = responses[0].data;
      final routeResponse = responses[1].data;

      // print('STAFF STATUS: ${responses[0].statusCode}');
      // print('STAFF DATA: $staffResponse');

      // print('ROUTE STATUS: ${responses[1].statusCode}');
      // print('ROUTE DATA: $routeResponse');

      final model = TransportationModel.fromResponses(
        staffResponse: staffResponse,
        routeResponse: routeResponse,
      );

      transportation.value = model;

      // print('STUDENT ASSIGNED: ${model.isAssigned}');
      // print('DRIVER: ${model.driverName}');
      // print('HELPER: ${model.helperName}');
      // print('STOPS: ${model.busStops.length}');

      // print('========================================');
    } on DioException catch (e) {
      // print('========== TRANSPORTATION ERROR ==========');
      // print('ERROR: ${e.message}');
      // print('STATUS: ${e.response?.statusCode}');
      // print('DATA: ${e.response?.data}');
      // print('==========================================');

      errorMessage.value =
          'Unable to load transportation details. Please retry.';
    } catch (e, stackTrace) {
      // print('OTHER TRANSPORTATION ERROR: $e');
      // print('STACK TRACE: $stackTrace');

      errorMessage.value =
          'Unable to load transportation details. Please retry.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshTransportation() async {
    await fetchTransportation();
  }
}
