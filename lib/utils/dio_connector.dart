// import 'package:dio/dio.dart';

// class DioConnection {
//   static final dio = Dio(
//     BaseOptions(
//       baseUrl: "https://stggems.vidyapp.com/api/",
//       headers: {
//         "Content-Type": "application/json",
//         "Accept": "application/json",
//       },
//     ),
//   );
// }




import 'package:dio/dio.dart';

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
  );
}
