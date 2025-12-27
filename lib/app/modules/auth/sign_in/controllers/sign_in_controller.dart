import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/models/login_response.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../repository/repository.dart';

class SignInController extends GetxController {
  final LoginAuthRepository _repository = LoginAuthRepository();
  final storage = const FlutterSecureStorage();

  var email = ''.obs;
  var password = ''.obs;
  var rememberMe = false.obs;

  // Validation error messages
  var emailError = ''.obs;
  var passwordError = ''.obs;

  var isLoading = false.obs;

  UserData? userData ;

  // Email validation method
  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  Future<void> login() async  {
    // Clear previous errors
    emailError.value = '';
    passwordError.value = '';

    // Validate email
    if (email.value.isEmpty) {
      emailError.value = 'Email is required';
    } else if (!isValidEmail(email.value)) {
      emailError.value = 'Please enter a valid email address';
    }

    // Validate password
    if (password.value.isEmpty) {
      passwordError.value = 'Password is required';
    }

    // Stop if there are validation errors
    if (emailError.value.isNotEmpty || passwordError.value.isNotEmpty) {
      return;
    }

    try {
      isLoading.value = true;

      final loginRes = await _repository.login(email.value, password.value);
      debugPrint('Login Response: ${loginRes.toString()}');
      // Save tokens & user data
      await storage.write(key: "accessToken", value: loginRes.data.accessToken);
      await storage.write(
        key: "refreshToken",
        value: loginRes.data.refreshToken,
      );
      await storage.write(key: "userId", value: loginRes.data.user.id);
      await storage.write(key: "role", value: loginRes.data.user.role);
      userData = loginRes.data.user;
      debugPrint('\n\n======= >>Available user data: $userData');

      Get.snackbar(
        "Success",
        loginRes.message,
        snackPosition: SnackPosition.BOTTOM,
      );

      // Navigate to dashboard
      Get.offAllNamed('/team-management-dashboard');
    } catch (e) {
      // Show user-friendly error message
      passwordError.value = 'Invalid credentials, please try again';
      Get.snackbar(
        "Login Failed",
        "Invalid email or password. Please try again.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
