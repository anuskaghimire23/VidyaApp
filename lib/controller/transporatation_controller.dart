import 'package:get/get.dart';

import 'package:vidya_app/model/bus_route_model.dart';
import 'package:vidya_app/model/transport_staff_model.dart';
import 'package:vidya_app/service/transportation_service.dart';


class TransportationController extends GetxController {

  final TransportationService service =
      TransportationService();

  // LOADING
  final RxBool _isLoading = false.obs;

  bool get isLoading => _isLoading.value;

  // ASSIGNMENT STATUS
  final RxBool _isAssigned = false.obs;

  bool get isAssigned => _isAssigned.value;

  // ERROR
  final RxString errorMessage = ''.obs;

  // STAFF LIST
  final RxList<TransportStaffModel> staffList =
      <TransportStaffModel>[].obs;

  // BUS ROUTE LIST
  final RxList<BusRouteModel> busRouteList =
      <BusRouteModel>[].obs;

  // GET DRIVER
  TransportStaffModel? get driver {
    try {
      return staffList.firstWhere(
        (staff) => staff.role.toLowerCase() == 'driver',
      );
    } catch (_) {
      return null;
    }
  }

  // GET HELPER
  TransportStaffModel? get helper {
    try {
      return staffList.firstWhere(
        (staff) => staff.role.toLowerCase() == 'helper',
      );
    } catch (_) {
      return null;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchTransportation();
  }

  // CHECK BUS NOT ASSIGNED MESSAGE
  bool isUnassignedResponse(dynamic response) {
    if (response is Map) {
      final message =
          response['message']?.toString().trim().toLowerCase() ?? '';

      return message == 'bus is not assigned';
    }

    return false;
  }

  // EXTRACT LIST FROM RESPONSE
  List<dynamic> getResponseList(dynamic response) {

    if (response is List) {
      return response;
    }

    if (response is Map && response['data'] is List) {
      return response['data'];
    }

    return [];
  }

  // FETCH TRANSPORTATION
  Future<void> fetchTransportation() async {

    try {
      _isLoading.value = true;
      errorMessage.value = '';

      // CALL BOTH APIS
      final results = await Future.wait([
        service.getTransportStaff(),
        service.getBusRoute(),
      ]);

      final staffResponse = results[0];
      final routeResponse = results[1];

      print('TRANSPORT STAFF: $staffResponse');
      print('BUS ROUTE: $routeResponse');

      // CONDITION 1:
      // STUDENT HAS NO BUS ASSIGNED
      if (isUnassignedResponse(staffResponse) ||
          isUnassignedResponse(routeResponse)) {

        staffList.clear();
        busRouteList.clear();

        _isAssigned.value = false;

        return;
      }

      // PARSE STAFF
      final staffData = getResponseList(staffResponse);

      staffList.value = staffData.map((e) {
        return TransportStaffModel.fromJson(
          Map<String, dynamic>.from(e),
        );
      }).toList();

      // PARSE BUS ROUTE
      final routeData = getResponseList(routeResponse);

      busRouteList.value = routeData.map((e) {
        return BusRouteModel.fromJson(
          Map<String, dynamic>.from(e),
        );
      }).toList();

      // CONDITION 2:
      // BOTH STAFF AND ROUTE MUST BE AVAILABLE
      _isAssigned.value =
          staffList.isNotEmpty && busRouteList.isNotEmpty;

    } catch (e) {

      staffList.clear();
      busRouteList.clear();

      _isAssigned.value = false;

      errorMessage.value = 'Unable to load transportation';

      print('TRANSPORTATION ERROR: $e');

    } finally {
      _isLoading.value = false;
    }
  }

  // REFRESH TRANSPORTATION
  Future<void> refreshTransportation() async {
    await fetchTransportation();
  }
}