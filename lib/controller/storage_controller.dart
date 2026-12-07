
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';

// class StorageController extends GetxController {
//   final box = GetStorage();

//   // SAVE LOGIN DETAILS
//   Future<void> saveLogin(String token, String email) async {
//     await box.write("token", token);
//     await box.write("email", email);
//   }

//   // GET TOKEN
//   String? getToken() {
//     return box.read("token");
//   }

//   // GET EMAIL
//   String? getEmail() {
//     return box.read("email");
//   }

//   // DELETE LOGIN DETAILS
//   Future<void> deleteToken() async {
//     await box.remove("token");
//     await box.remove("email");
//   }
// }


import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class StorageController extends GetxController {
  final GetStorage box = GetStorage();

  Future<void> saveLogin(String token, String email) async {
    await box.write("token", token);
    await box.write("email", email);
  }

  String? getToken() {
    return box.read<String>("token");
  }

  String? getEmail() {
    return box.read<String>("email");
  }

  Future<void> deleteToken() async {
    await box.remove("token");
    await box.remove("email");
  }
}
