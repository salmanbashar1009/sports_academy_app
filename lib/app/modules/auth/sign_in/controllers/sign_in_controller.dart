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

      // Navigate to Team Management Dashboard
      // The dashboard automatically shows the correct view based on role:
      // - Player role → PlayerView with bottom nav (Home, Calendar, Profile)
      // - Coach/Admin → HomeView with bottom nav (Home, Calendar, Team, Analytics, Profile)
      debugPrint(
        '🎯 Navigating to Team Management Dashboard (Role: $userRole)',
      );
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
