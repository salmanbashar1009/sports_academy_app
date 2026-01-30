import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';

class ResetPasswordController extends GetxController {
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  /// Password validation states
  final hasMinLength = false.obs;
  final hasUppercase = false.obs;
  final hasLowercase = false.obs;
  final hasNumber = false.obs;
  final hasSpecialChar = false.obs;

  /// Email from verification screen
  final email = ''.obs;

  /// Loading state
  final isLoading = false.obs;

  @override
  void onInit() {
    email.value = Get.arguments ?? '';
    print("📧 Email received in Reset Password: ${email.value}");
    super.onInit();
  }

  void validatePassword(String password) {
    hasMinLength.value = password.length >= 8;
    hasUppercase.value = password.contains(RegExp(r'[A-Z]'));
    hasLowercase.value = password.contains(RegExp(r'[a-z]'));
    hasNumber.value = password.contains(RegExp(r'[0-9]'));
    hasSpecialChar.value = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  bool get isPasswordValid {
    return hasMinLength.value &&
        hasUppercase.value &&
        hasLowercase.value &&
        hasNumber.value &&
        hasSpecialChar.value;
  }

  // ==============================
  // RESET PASSWORD API
  // ==============================
  Future<bool> resetPassword() async {
    print("\n🔵 ===== RESET PASSWORD STARTED =====");
    print("📧 Email: ${email.value}");
    print("🔒 New Password: ${passwordController.text}");
    print("🔒 Confirm Password: ${confirmPasswordController.text}");

    // Validation
    if (email.value.isEmpty) {
      print("⚠️ Email is missing");
      Get.snackbar(
        "Error",
        "Email is missing. Please try again.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (passwordController.text.isEmpty) {
      print("⚠️ Password is empty");
      Get.snackbar(
        "Error",
        "Please enter a password",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (!isPasswordValid) {
      print("⚠️ Password doesn't meet requirements");
      Get.snackbar(
        "Error",
        "Password doesn't meet all requirements",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      print("⚠️ Passwords don't match");
      Get.snackbar(
        "Error",
        "Passwords don't match",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    try {
      isLoading.value = true;
      print("⏳ Calling API...");

      final response = await ApiService().post(
        path: Urls.resetPassword,
        data: {"email": email.value, "newPassword": passwordController.text},
      );

      print("✅ Reset Password Success → $response");

      // Get.snackbar(
      //   "Success",
      //   "Password reset successfully! Please login with your new password.",
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.green,
      //   colorText: Colors.white,
      //   duration: const Duration(seconds: 3),
      // );

      return true; // ✅ Success
    } catch (e) {
      print("❌ Reset Password Error → $e");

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
      print("🔵 ===== RESET PASSWORD ENDED =====\n");
    }
  }

  @override
  void onClose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
