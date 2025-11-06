import 'dart:async';

import 'package:get/get.dart';

class VerifyAccountController extends GetxController {
  //TODO: Implement VerifyAccountController
  var countdown = 60.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  void startTimer() {
    countdown.value = 60;
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (countdown.value > 0) {
        countdown.value--;
      } else {
        timer.cancel();
      }
    });
  }

  void resendCode() {
    if (countdown.value == 0) {
      startTimer();
      // Add your resend OTP logic here
      Get.snackbar(
        'OTP Sent',
        'A new code has been sent to your device',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  String get formattedTime {
    int minutes = countdown.value ~/ 60;
    int seconds = countdown.value % 60;
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
