import 'dart:convert';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';

import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';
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

  // Email validation method
  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  Future<void> login() async {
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
      debugPrint('✅ Login Response: ${loginRes.toString()}');
      const JsonEncoder encoder = JsonEncoder.withIndent('  ');
      debugPrint('📋 Full Response: ${encoder.convert(loginRes.toJson())}');

      // Check if login was successful
      if (!loginRes.success) {
        debugPrint('❌ Login failed: ${loginRes.message}');
        passwordError.value = loginRes.message;
        return;
      }

      // Save tokens & user data
      await storage.write(key: "accessToken", value: loginRes.data.accessToken);
      // Save to 'auth_token' so ApiService interceptor can pick it up
      await storage.write(key: "auth_token", value: loginRes.data.accessToken);
      await storage.write(
        key: "refreshToken",
        value: loginRes.data.refreshToken,
      );
      await storage.write(key: "userId", value: loginRes.data.user.id);
      await storage.write(key: "role", value: loginRes.data.user.role);

      final myCreatedTeams = loginRes.data.user.myCreatedTeams;
      debugPrint("Status: Storing myCreatedTeams -> $myCreatedTeams");
      await storage.write(
        key: "myCreatedTeams",
        value: jsonEncode(myCreatedTeams ?? []),
      );

      final userRole = loginRes.data.user.role;
      if (userRole == 'admin' &&
          (loginRes.data.user.myCreatedTeams?.isNotEmpty ?? false)) {
        await storage.write(
          key: "teamId",
          value: loginRes.data.user.myCreatedTeams![0],
        );
      } else {
        await storage.write(
          key: "teamId",
          value: loginRes.data.user.teamId ?? '',
        );
      }

      // Always save auth token and teamId to StorageService (needed for current session)
      final storageService = StorageService();
      await storageService.saveAuthToken(loginRes.data.accessToken);

      final teamId =
          userRole == 'admin' &&
              (loginRes.data.user.myCreatedTeams?.isNotEmpty ?? false)
          ? loginRes.data.user.myCreatedTeams![0]
          : loginRes.data.user.teamId;

      if (teamId != null && teamId.isNotEmpty) {
        await storageService.saveTeamId(teamId);
      }

      // Persist for auto-login on app restart if rememberMe is checked
      if (rememberMe.value) {
        // Already saved above, this is for future app restarts
      }

      Utils.showSuccessMsg(msg: 'Success! \${loginRes.message}');

      // Navigate to dashboard
      Get.offAllNamed(Routes.teamManagementDashboard);
    } catch (e) {
      // Show user-friendly error message
      debugPrint('❌ EXCEPTION in login: $e');
      debugPrint('❌ Stack trace: ${StackTrace.current}');
      passwordError.value = 'Error: ${e.toString()}';
      Utils.showErrorMsg(msg: 'Login Error: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }
}
