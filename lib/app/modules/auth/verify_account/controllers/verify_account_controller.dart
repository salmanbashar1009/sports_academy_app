import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';

class VerifyAccountController extends GetxController {
  var countdown = 60.obs;
  Timer? _timer;

  final email = ''.obs; // Email from previous screen
  final otp = ''.obs; // User entered OTP
  final isLoading = false.obs;

  @override
  void onInit() {
    email.value = Get.arguments ?? '';
    super.onInit();
    startTimer();
  }

  // ==============================
  // VERIFY OTP API
  // ==============================
  Future<bool> verifyOtp() async {
    if (email.value.isEmpty || otp.value.isEmpty) {
      debugPrint("⚠️ Email or OTP missing");
      Get.snackbar(
        "Error",
        "Email or OTP is missing",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    try {
      isLoading.value = true;

      final response = await ApiService().post(
        path: Urls.verifyOtp,
        data: {"email": email.value, "otp": otp.value},
      );

      debugPrint("✅ OTP Verified → $response");

      // Get.snackbar(
      //   "Success",
      //   "OTP verified successfully",
      //   snackPosition: SnackPosition.BOTTOM,
      //   duration: const Duration(seconds: 2),
      // );

      return true; // ✅ Success
    } catch (e) {
      debugPrint("❌ Verify OTP Error → $e");

      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      return false; // ❌ Failed
    } finally {
      isLoading.value = false;
    }
  }

  // ==============================
  // RESEND OTP
  // ==============================
  Future<void> resendOtp() async {
    if (email.value.isEmpty) {
      debugPrint("⚠️ Email is empty");
      return;
    }

    try {
      final response = await ApiService().post(
        path: Urls.sendOtp,
        data: {"email": email.value},
      );

      debugPrint("🔄 OTP Resent → $response");

      Get.snackbar(
        'OTP Sent',
        'A new code has been sent',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      debugPrint("❌ Resend OTP Error → $e");
      Get.snackbar(
        "Error",
        "Failed to resend OTP",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // ==============================
  // TIMER
  // ==============================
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
      resendOtp();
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
