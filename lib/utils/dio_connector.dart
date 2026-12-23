
import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';

class DioConnection {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: "https://stggems.vidyapp.com/api/",
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    ),
  )..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (options.extra["skipAuth"] == true) {
            options.headers.remove("Authorization");
            return handler.next(options);
          }

          final box = GetStorage();
          final token = box.read<String>("token");

          if (token != null && token.trim().isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          } else {
            options.headers.remove("Authorization");
          }

          handler.next(options);
        },

        onError: (DioException error, handler) {
          // Keep the error available for debugging.
          print("API ERROR: ${error.message}");
          print("API URL: ${error.requestOptions.uri}");
          print("STATUS CODE: ${error.response?.statusCode}");
          print("RESPONSE: ${error.response?.data}");

          handler.next(error);
        },
      ),
    );
}
