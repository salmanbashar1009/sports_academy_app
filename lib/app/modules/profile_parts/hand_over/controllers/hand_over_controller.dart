import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../profile/controllers/profile_controller.dart';

class HandOverController extends GetxController {
  final emailController = TextEditingController();
  final oldPasswordController = TextEditingController();
  final passwordController = TextEditingController();
  final teamNameController = TextEditingController();

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCurrentData();
  }

  void _loadCurrentData() {
    if (Get.isRegistered<ProfileController>()) {
      final profileCtrl = Get.find<ProfileController>();
      final user = profileCtrl.userResponse.value?.data;

      // Populate controllers with existing data from storage or user response
      teamNameController.text = profileCtrl.storageTeamName.value.isNotEmpty
          ? profileCtrl.storageTeamName.value
          : (user?.teamName ?? '');

      emailController.text = profileCtrl.storageEmail.value.isNotEmpty
          ? profileCtrl.storageEmail.value
          : (user?.email ?? '');

      debugPrint(
        '📦 Hand Over - Loaded Current Data: ${teamNameController.text}, ${emailController.text}',
      );
    }
  }

  // Password visibility
  final isOldPasswordVisible = false.obs;
  final isNewPasswordVisible = false.obs;

  // Validation errors
  final emailError = ''.obs;
  final oldPasswordError = ''.obs;
  final newPasswordError = ''.obs;
  final teamNameError = ''.obs;

  final ApiService _apiService = ApiService();

  void toggleOldPasswordVisibility() =>
      isOldPasswordVisible.value = !isOldPasswordVisible.value;
  void toggleNewPasswordVisibility() =>
      isNewPasswordVisible.value = !isNewPasswordVisible.value;

  bool validate() {
    bool isValid = true;

    // Clear previous errors
    emailError.value = '';
    oldPasswordError.value = '';
    newPasswordError.value = '';
    teamNameError.value = '';

    // Passwords validation only triggers if at least one password field is not empty
    if (oldPasswordController.text.isNotEmpty ||
        passwordController.text.isNotEmpty) {
      if (oldPasswordController.text.isEmpty) {
        oldPasswordError.value = 'Old password is required';
        isValid = false;
      }

      if (passwordController.text.isEmpty) {
        newPasswordError.value = 'New password is required';
        isValid = false;
      } else {
        // Regex for at least one uppercase, one lowercase, one number, one symbol, and min 6 characters
        final passwordRegex = RegExp(
          r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{6,}$',
        );

        if (!passwordRegex.hasMatch(passwordController.text)) {
          newPasswordError.value =
              'Password must contain at least one uppercase, one lowercase, one number, one symbol, and be at least 6 characters long';
          isValid = false;
        }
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
      if (oldPasswordController.text.isNotEmpty) {
        data["oldPassword"] = oldPasswordController.text;
      }
      if (passwordController.text.isNotEmpty) {
        data["newPassword"] = passwordController.text;
      }

      // If we have other fields like email or team name, we might need a different endpoint,
      // but for now we follow the user's specific request for the change-password API.
      // If the user wants to update email/team name here too, we can add that logic.

      if (data.isEmpty &&
          teamNameController.text.isEmpty &&
          emailController.text.isEmpty) {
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

      // 🏆 Update Team Name if present
      if (teamNameController.text.isNotEmpty) {
        final storage = const FlutterSecureStorage();
        String? teamId = await storage.read(key: 'teamId');

        if (teamId != null && teamId.isNotEmpty) {
          final teamResponse = await _apiService.put(
            path: '/team/$teamId',
            data: {"teamName": teamNameController.text},
          );
          debugPrint('Update Team Response: $teamResponse');
        } else {
          debugPrint('⚠️ Team ID not found in storage for update');
        }
      }

      // 📧 Update Email if present
      if (emailController.text.isNotEmpty) {
        final emailResponse = await _apiService.put(
          path: '/user/profile',
          data: {"email": emailController.text},
        );
        debugPrint('Update Email Response: $emailResponse');
      }

      Get.snackbar(
        'Success',
        'Update successful',
        backgroundColor: Colors.green.shade100,
        snackPosition: SnackPosition.BOTTOM,
      );

      // Clear password fields for security
      oldPasswordController.clear();
      passwordController.clear();
      teamNameController.clear();
      emailController.clear();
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
