import 'dart:convert';
import 'package:bikelog_strive_app/app/core/services/api_services/api_exception.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';

import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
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
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');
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
        // passwordError.value = loginRes.message;

        _handleLoginError(loginRes.message);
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

      final userRole = loginRes.data.user.role.toLowerCase();
      await storage.write(key: "role", value: userRole);

      // Save player profile data
      await storage.write(
        key: "firstName",
        value: loginRes.data.user.firstName,
      );
      await storage.write(key: "lastName", value: loginRes.data.user.lastName);
      await storage.write(
        key: "profileImageUrl",
        value: loginRes.data.user.imageUrl,
      );
      await storage.write(key: "email", value: loginRes.data.user.email);
      if (loginRes.data.user.teamName != null) {
        await storage.write(
          key: "teamName",
          value: loginRes.data.user.teamName!,
        );
      }
      if (loginRes.data.user.sport != null &&
          loginRes.data.user.sport!.isNotEmpty) {
        await storage.write(key: "sport", value: loginRes.data.user.sport!);
      } else if (loginRes.data.sport != null &&
          loginRes.data.sport!.isNotEmpty) {
        await storage.write(key: "sport", value: loginRes.data.sport!);
      }

      // Verify role was saved
      final savedRoleCheck = await storage.read(key: "role");
      debugPrint('💾 Role saved: "$userRole" → Verified: "$savedRoleCheck"');

      final myCreatedTeams = loginRes.data.user.myCreatedTeams;
      debugPrint("Status: Storing myCreatedTeams -> $myCreatedTeams");
      await storage.write(
        key: "myCreatedTeams",
        value: jsonEncode(myCreatedTeams ?? []),
      );

      final userTeamId = loginRes.data.user.teamId;
      final userMyCreatedTeams = loginRes.data.user.myCreatedTeams;

      debugPrint('🔍 User Details:');
      debugPrint('   Role: $userRole');
      debugPrint('   TeamId: $userTeamId');
      debugPrint('   MyCreatedTeams: $userMyCreatedTeams');
      debugPrint(
        '   MyCreatedTeams is empty?: ${userMyCreatedTeams?.isEmpty ?? true}',
      );

      String? teamIdToSave;

      // Extract teamId based on role
      if (userRole == 'admin') {
        // Admin: Get first team from myCreatedTeams array
        if (userMyCreatedTeams != null && userMyCreatedTeams.isNotEmpty) {
          teamIdToSave = userMyCreatedTeams[0];
          debugPrint('✅ Admin with myCreatedTeams[0]: $teamIdToSave');
        } else {
          debugPrint('⚠️ Admin has no myCreatedTeams');
        }
      } else if (userRole == 'coach' || userRole == 'player') {
        // Coach & Player: Get from direct teamId field
        if (userTeamId != null && userTeamId.isNotEmpty) {
          teamIdToSave = userTeamId;
          debugPrint('✅ $userRole with teamId: $teamIdToSave');
        } else {
          debugPrint('⚠️ $userRole has no teamId assigned');
        }
      }

      // Save teamId if available
      if (teamIdToSave != null && teamIdToSave.isNotEmpty) {
        await storage.write(key: "teamId", value: teamIdToSave);
        debugPrint('📝 Saved teamId to storage: $teamIdToSave');
      } else {
        debugPrint('⚠️ No teamId to save for role: $userRole');
      }

      // Always save auth token, teamId, and role to StorageService (needed for current session)
      final storageService = StorageService();

      // Save auth token
      await storageService.saveAuthToken(loginRes.data.accessToken);
      debugPrint('✅ Saved authToken to StorageService');

      // Save role to GetStorage (IMPORTANT: Dashboard reads from here!)
      await storageService.saveRole(userRole);
      debugPrint('✅ Saved role to StorageService (GetStorage): $userRole');

      // Save sport for dynamic session icons
      if (loginRes.data.sport != null && loginRes.data.sport!.isNotEmpty) {
        await storageService.saveSport(loginRes.data.sport!);
        debugPrint('✅ Saved sport to StorageService: ${loginRes.data.sport}');
      } else {
        debugPrint('⚠️ No sport data in login response');
      }

      // Verify role was saved
      final verifiedRole = storageService.userRole;
      debugPrint(
        '🔍 Verification - Retrieved role from StorageService: "$verifiedRole"',
      );

      if (teamIdToSave != null && teamIdToSave.isNotEmpty) {
        await storageService.saveTeamId(teamIdToSave);
        debugPrint('✅ Saved teamId to StorageService: $teamIdToSave');

        // Verify it was saved
        final savedTeamId = storageService.teamId;
        debugPrint(
          '🔍 Verification - Retrieved teamId from StorageService: $savedTeamId',
        );
      } else {
        debugPrint(
          '❌ Failed to save teamId to StorageService - teamIdToSave is null or empty!',
        );
      }

      Utils.showSuccessMsg(msg: 'Success! ${loginRes.message}');

      // Fetch user profile data (ProfileController will initialize and call getUserById)
      final profileController = Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController());

      // Trigger immediate profile data fetch with newly logged-in user
      await profileController.getUserById();
      debugPrint('✅ Profile data fetched after login');

      // Navigate to Team Management Dashboard
      // The dashboard automatically shows the correct view based on role:
      // - Player role → PlayerView with bottom nav (Home, Calendar, Profile)
      // - Coach/Admin → HomeView with bottom nav (Home, Calendar, Team, Analytics, Profile)
      debugPrint(
        '🎯 Navigating to Team Management Dashboard (Role: $userRole)',
      );
      Get.offAllNamed(Routes.teamManagementDashboard);
    } on ApiException catch (e) {
      debugPrint('❌ API EXCEPTION in login: ${e.message}');
      debugPrint('❌ Status Code: ${e.statusCode}');
      _handleLoginError(e.message);
    } catch (e) {
      debugPrint('❌ UNEXPECTED EXCEPTION in login: $e');
      debugPrint('❌ Stack trace: ${StackTrace.current}');

      // Check if it's a "User not found" error
      String errorMessage = e.toString();
      if (errorMessage.contains('User not found')) {
        passwordError.value = 'User does not exist';
        Utils.showErrorMsg(
          msg: 'User does not exist. Please check your email and try again.',
        );
      } else {
        // passwordError.value = 'Error: $errorMessage';
        Utils.showErrorMsg(msg: 'Login Error');
      }
      _handleLoginError('An unexpected error occurred. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  /// Centralized error handling for login failures
  void _handleLoginError(String errorMessage) {
    // Normalize error message
    final normalizedMessage = errorMessage.toLowerCase();

    // Map specific API errors to user-friendly messages
    if (normalizedMessage.contains('user not found') ||
        normalizedMessage.contains('user does not exist')) {
      passwordError.value = 'User not found. Please check your email.';
      Utils.showErrorMsg(
        msg:
            'This email is not registered. Please sign up or check your email.',
      );
    } else if (normalizedMessage.contains('invalid password') ||
        normalizedMessage.contains('password is incorrect') ||
        normalizedMessage.contains('wrong password')) {
      passwordError.value = 'Incorrect password';
      Utils.showErrorMsg(msg: 'The password you entered is incorrect.');
    } else if (normalizedMessage.contains('invalid email') ||
        normalizedMessage.contains('email is required')) {
      emailError.value = 'Invalid email address';
      Utils.showErrorMsg(msg: 'Please enter a valid email address.');
    } else if (normalizedMessage.contains('too many attempts') ||
        normalizedMessage.contains('account locked')) {
      passwordError.value = 'Account temporarily locked';
      Utils.showErrorMsg(
        msg:
            'Too many login attempts. Please try again later or reset your password.',
      );
    } else if (normalizedMessage.contains('network') ||
        normalizedMessage.contains('connection') ||
        normalizedMessage.contains('timeout')) {
      Utils.showErrorMsg(
        msg:
            'Network error. Please check your internet connection and try again.',
      );
    } else {
      // Generic error message for unknown errors
      passwordError.value = 'Login failed';
      Utils.showErrorMsg(msg: 'Login failed: $errorMessage');
    }
  }
}
