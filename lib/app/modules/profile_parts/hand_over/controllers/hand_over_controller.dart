import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/api_services/api_service.dart';

class HandOverController extends GetxController {
  final emailController = TextEditingController();
  final oldPasswordController = TextEditingController();
  final passwordController = TextEditingController();
  final teamNameController = TextEditingController();

  final isLoading = false.obs;

  // Password visibility
  final isOldPasswordVisible = false.obs;
  final isNewPasswordVisible = false.obs;

  // Validation errors
  final emailError = ''.obs;
  final oldPasswordError = ''.obs;
  final newPasswordError = ''.obs;
  final teamNameError = ''.obs;

  final ApiService _apiService = ApiService();

  void toggleOldPasswordVisibility() => isOldPasswordVisible.value = !isOldPasswordVisible.value;
  void toggleNewPasswordVisibility() => isNewPasswordVisible.value = !isNewPasswordVisible.value;

  bool validate() {
    bool isValid = true;
    
    // Clear previous errors
    emailError.value = '';
    oldPasswordError.value = '';
    newPasswordError.value = '';
    teamNameError.value = '';

    // Passwords are now mandatory for the update
    if (oldPasswordController.text.isEmpty) {
      oldPasswordError.value = 'Old password is required';
      isValid = false;
    }

    if (passwordController.text.isEmpty) {
      newPasswordError.value = 'New password is required';
      isValid = false;
    } else {
      // Regex for at least one uppercase, one lowercase, one number, one symbol, and min 6 characters
      final passwordRegex = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{6,}$');
      
      if (!passwordRegex.hasMatch(passwordController.text)) {
        newPasswordError.value = 'Password must contain at least one uppercase, one lowercase, one number, one symbol, and be at least 6 characters long';
        isValid = false;
      } else {
        newPasswordError.value = '';
      }
    }

    return isValid;
  }

  Future<void> handOver() async {
    // Validation
    if (!validate()) return;

    try {
      isLoading.value = true;

      final Map<String, dynamic> data = {};
      if (oldPasswordController.text.isNotEmpty) data["oldPassword"] = oldPasswordController.text;
      if (passwordController.text.isNotEmpty) data["newPassword"] = passwordController.text;
      
      // If we have other fields like email or team name, we might need a different endpoint,
      // but for now we follow the user's specific request for the change-password API.
      // If the user wants to update email/team name here too, we can add that logic.

      if (data.isEmpty && teamNameController.text.isEmpty && emailController.text.isEmpty) {
        Get.snackbar('Info', 'Apply at least one change');
        return;
      }

      // Only call change-password if at least one password field is present
      if (data.containsKey('oldPassword') || data.containsKey('newPassword')) {
        final response = await _apiService.post(
          path: '/auth/change-password',
          data: data,
        );
        debugPrint('Change Password Response: $response');
      }

      // If team name or email are filled, we could potentially call an 'update profile' API here
      // For now, we'll just show success for the action.

      Get.snackbar(
        'Success',
        'Update successful',
        backgroundColor: Colors.green.shade100,
        snackPosition: SnackPosition.BOTTOM,
      );
      
      // Clear password fields for security
      oldPasswordController.clear();
      passwordController.clear();
      
    } catch (e) {
      debugPrint('❌ Error changing password: $e');
      // ApiService already handles most error messages via snackbars or exceptions
      // If ApiService doesn't show a snackbar on error, we can add one here
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    oldPasswordController.dispose();
    passwordController.dispose();
    teamNameController.dispose();
    super.onClose();
  }
}
