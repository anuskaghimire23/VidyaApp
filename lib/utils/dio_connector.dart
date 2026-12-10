import 'package:dio/dio.dart';
import 'package:get_storage/get_storage.dart';

class DioConnection {
  static final Dio dio =
      Dio(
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
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              final box = GetStorage();

              // Get saved login token
              final token = box.read<String>("token");

              // Attach token to API request
              if (token != null && token.isNotEmpty) {
                options.headers["Authorization"] = "Bearer $token";
              }

              // print("API URL: ${options.uri}");
              // print("TOKEN AVAILABLE: ${token != null && token.isNotEmpty}");

              handler.next(options);
            },
          ),
        );
}
