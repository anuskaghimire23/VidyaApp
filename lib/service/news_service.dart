import 'package:vidya_app/utils/dio_connector.dart';

class NewsService {

  static Future<List<dynamic>> getNews() async {
    final response = await DioConnection.dio.post('news');
    return response.data;
  }

  static Future<List<dynamic>> getNotice() async {
    final response = await DioConnection.dio.post('notice');
    return response.data;
  }

  static Future<dynamic> getNewsById(int id) async {
    final response = await DioConnection.dio.get(
      'newsnotificationById/$id',
    );

    return response.data;
  }
}