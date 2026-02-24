import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../../../../core/utils/utils.dart';

class ResetPasswordController extends GetxController {
  // change password controller
  final oldPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmNewPasswordController = TextEditingController();

  // reset password controller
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
    debugPrint("📧 Email received in Reset Password: ${email.value}");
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
    debugPrint("\n🔵 ===== RESET PASSWORD STARTED =====");
    debugPrint("📧 Email: ${email.value}");
    debugPrint("🔒 New Password: ${passwordController.text}");
    debugPrint("🔒 Confirm Password: ${confirmPasswordController.text}");

    // Validation
    if (email.value.isEmpty) {
      debugPrint("⚠️ Email is missing");
      Utils.showErrorMsg(msg: "Email is missing. Please try again.");
      return false;
    }

    if (passwordController.text.isEmpty) {
      debugPrint("⚠️ Password is empty");
      Utils.showErrorMsg(msg: "Please enter a password");
      return false;
    }

    if (!isPasswordValid) {
      debugPrint("⚠️ Password doesn't meet requirements");
      Utils.showErrorMsg(msg: "Password doesn't meet all requirements");
      return false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      debugPrint("⚠️ Passwords don't match");
      Utils.showErrorMsg(msg: "Passwords don't match");
      return false;
    }

    try {
      isLoading.value = true;
      debugPrint("⏳ Calling API...");

      final response = await ApiService().post(
        path: Urls.resetPassword,
        data: {"email": email.value, "newPassword": passwordController.text},
      );

      debugPrint("✅ Reset Password Success → $response");
      Utils.showSuccessMsg(msg: "Password reset successfully!");

      return true; // ✅ Success
    } catch (e) {
      debugPrint("❌ Reset Password Error → $e");
      Utils.showErrorMsg(msg: e.toString());
      return false; // ❌ Failed
    } finally {
      isLoading.value = false;
      debugPrint("🔵 ===== RESET PASSWORD ENDED =====\n");
    }
  }

  // ==============================
  // CHANGE PASSWORD API
  // ==============================
  Future<bool> changePassword() async {
    debugPrint("\n🔵 ===== CHANGE PASSWORD STARTED =====");
    debugPrint("🔒 Old Password: ${oldPasswordController.text}");
    debugPrint("🔒 New Password: ${newPasswordController.text}");
    debugPrint("🔒 Confirm Password: ${confirmNewPasswordController.text}");

    // Validation
    if (oldPasswordController.text.isEmpty) {
      Utils.showErrorMsg(msg: "Please enter your current password");
      return false;
    }

    if (newPasswordController.text.isEmpty) {
      Utils.showErrorMsg(msg: "Please enter a new password");
      return false;
    }

    if (!isPasswordValid) {
      Utils.showErrorMsg(msg: "New password doesn't meet all requirements");
      return false;
    }

    if (newPasswordController.text != confirmNewPasswordController.text) {
      Utils.showErrorMsg(msg: "Passwords don't match");
      return false;
    }

    try {
      isLoading.value = true;
      debugPrint("⏳ Calling Change Password API...");

      // Get token from secure storage
      final storage = ApiService().storage;
      final token = await storage.read(key: 'accessToken');

      final response = await ApiService().post(
        path: Urls.changePassword,
        token: token,
        data: {
          "oldPassword": oldPasswordController.text,
          "newPassword": newPasswordController.text,
        },
      );

      debugPrint("✅ Change Password Success → $response");
      Utils.showSuccessMsg(msg: "Password changed successfully!");

      return true;
    } catch (e) {
      debugPrint("❌ Change Password Error → $e");
      Utils.showErrorMsg(msg: e.toString());
      return false;
    } finally {
      isLoading.value = false;
      debugPrint("🔵 ===== CHANGE PASSWORD ENDED =====\n");
    }
  }

  @override
  void onClose() {
    oldPasswordController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
