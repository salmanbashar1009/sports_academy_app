import 'package:get/get.dart';

class ProfileController extends GetxController {
  //Implement ProfileController

  final count = 0.obs;

  void increment() => count.value++;

  /// Handles value changes from dropdown and performs navigation if needed
  void handleValueChange(String value) {
    if (value == 'Hurling') {
      Get.toNamed("/match");
    }
  }
}