
import 'package:dio/dio.dart';
import 'package:vidya_app/utils/dio_connector.dart';

class FinanceService {
  final Dio dio;

  FinanceService({Dio? dio})
      : dio = (dio != null && dio.options.baseUrl.isNotEmpty)
            ? dio
            : DioConnection.dio;

  Future<List<dynamic>> fetchBankDetails() async {
    try {
      final response = await dio.get('bank-details');

      final data = response.data['data'];

      if (data is List) {
        return data;
      }

      return [];
    } catch (e) {
      rethrow;
    }
  }
}
