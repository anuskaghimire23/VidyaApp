import 'package:vidya_app/utils/dio_connector.dart';
import 'package:vidya_app/model/message_model.dart';

class MessageService {

  // Get all school messages
  static Future<MessageModel> getMessages() async {
    final response = await DioConnection.dio.get('message');

    print("MESSAGE API RESPONSE: ${response.data}");

    return MessageModel.fromJson(
      Map<String, dynamic>.from(response.data),
    );
  }

  // Get one message by ID
  static Future<Datum> getMessageById(int id) async {
    final response = await DioConnection.dio.post('message/$id');

    print("MESSAGE DETAIL RESPONSE: ${response.data}");

    dynamic result = response.data;

    // Handle a response wrapped inside "data"
    if (result is Map && result['data'] is Map) {
      result = result['data'];
    }

    return Datum.fromJson(
      Map<String, dynamic>.from(result),
    );
  }
}