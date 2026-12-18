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
          // Do not attach old token to login request
          if (options.extra["skipAuth"] == true) {
            options.headers.remove("Authorization");
            return handler.next(options);
          }

          final box = GetStorage();
          final token = box.read<String>("token");

          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }

          handler.next(options);
        },
      ),
    );
}