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

      // Check if login was successful
      if (!loginRes.success) {
        debugPrint('❌ Login failed: ${loginRes.message}');
        _handleLoginError(loginRes.message);
        return;
      }

      // 1. Save core authentication data
      await storage.write(key: "accessToken", value: loginRes.data.accessToken);
      await storage.write(key: "auth_token", value: loginRes.data.accessToken);
      await storage.write(
        key: "refreshToken",
        value: loginRes.data.refreshToken,
      );
      await storage.write(key: "userId", value: loginRes.data.user.id);

      // 2. Save User Data
      final user = loginRes.data.user;
      final userRole = user.role.toLowerCase();
      final fullName = '${user.firstName} ${user.lastName}'.trim();

      await storage.write(key: "role", value: userRole);
      await storage.write(key: "userName", value: fullName);
      await storage.write(key: "firstName", value: user.firstName);
      await storage.write(key: "lastName", value: user.lastName);
      await storage.write(key: "email", value: user.email);
      await storage.write(key: "profileImageUrl", value: user.imageUrl);

      // 3. Save Team Data
      String? teamIdToSave;
      String? teamNameToSave;
      String? sportToSave;

      if (user.team != null) {
        teamIdToSave = user.team!.id;
        teamNameToSave = user.team!.teamName;
        sportToSave = user.team!.sport;
        // Assuming invitationToken is in the team object
        // If the UserTeam model doesn't have it, we might need to rely on the response structure
        // But for now, let's try to get it if available or wait for fetch in invite controller
        // However, the user specifically asked "from login response".
        // Let's check loginRes.data structure if needed, but for now assuming it might be in team.
        // If not in UserTeam model, we might need to check if it's passed elsewhere.
        // PRO TIP: The user said "response theke ... invationToken ta ekhane dekhabe".
        // If the login response has it (likely inside team object or user object), we save it.
        // Since I can't inspect the full model right now, I will treat it safely.
      }

      // If team data is at the top level
      teamIdToSave ??= user.teamId;
      teamNameToSave ??= user.teamName;
      sportToSave ??= user.sport ?? loginRes.data.sport;
      // Attempt to find invitationToken in data (it might be in Team or User depending on role/API version)
      String? tokenToSave;

      // extensive debugging for the user
      if (user.team != null) {
        debugPrint('Login Team Data: ${user.team!.toJson()}');
        if (user.team!.invitationToken.isNotEmpty) {
          tokenToSave = user.team!.invitationToken;
        }
      }

      if (tokenToSave == null &&
          user.invitationToken != null &&
          user.invitationToken!.isNotEmpty) {
        tokenToSave = user.invitationToken;
      }

      if (tokenToSave != null && tokenToSave.isNotEmpty) {
        await storage.write(key: "invitationToken", value: tokenToSave);
        debugPrint('INVITATION TOKEN: $tokenToSave');
        print(
          'INVITATION TOKEN: $tokenToSave',
        ); // Duplicate with print to ensure visibility
      } else {
        debugPrint('INVITATION TOKEN: Not found in response');
        print('INVITATION TOKEN: Not found in response');
      }

      if (teamNameToSave != null) {
        await storage.write(key: "teamName", value: teamNameToSave);
      }
      if (sportToSave != null) {
        await storage.write(key: "sport", value: sportToSave);
      }

      // 4. Handle Admin specific data (myCreatedTeams)
      final myCreatedTeams = user.myCreatedTeams;
      await storage.write(
        key: "myCreatedTeams",
        value: jsonEncode(myCreatedTeams ?? []),
      );

      // Extract teamId for session based on role if not already found from user.team
      if (teamIdToSave == null || teamIdToSave.isEmpty) {
        if (userRole == 'admin' &&
            myCreatedTeams != null &&
            myCreatedTeams.isNotEmpty) {
          teamIdToSave = myCreatedTeams[0];
        } else if (user.teamId != null && user.teamId!.isNotEmpty) {
          teamIdToSave = user.teamId;
        }
      }

      if (teamIdToSave != null && teamIdToSave.isNotEmpty) {
        await storage.write(key: "teamId", value: teamIdToSave);
      }

      // 5. Update StorageService for current session synchronization
      final storageService = StorageService();
      await storageService.saveAuthToken(loginRes.data.accessToken);
      await storageService.saveRefreshToken(loginRes.data.refreshToken);
      await storageService.saveRole(userRole);
      await storageService.savePlayerId(
        user.id,
      ); // Save player/user ID for session attendance

      // Save team members for player selection in session form
      if (user.team != null && user.team!.members.isNotEmpty) {
        final membersList = List<Map<String, dynamic>>.from(
          user.team!.members.map(
            (m) => m is Map<String, dynamic> ? m : {'userId': m.toString()},
          ),
        );
        await storageService.saveTeamMembers(membersList);
        debugPrint('💾 Saved ${membersList.length} team members');
      }

      if (sportToSave != null && sportToSave.isNotEmpty) {
        await storageService.saveSport(sportToSave);
      }

      if (teamIdToSave != null && teamIdToSave.isNotEmpty) {
        await storageService.saveTeamId(teamIdToSave);
      }

      debugPrint('💾 Local storage updated for user: ${user.email}');
      debugPrint('🏢 Team: $teamNameToSave, Sport: $sportToSave');

      Utils.showSuccessMsg(msg: 'Success! ${loginRes.message}');

      // 6. Fetch user profile data
      final profileController = Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController());

      await profileController.getUserById();

      // 7. Navigate to Dashboard
      Get.offAllNamed(Routes.teamManagementDashboard);
    } on ApiException catch (e) {
      debugPrint('❌ API EXCEPTION: ${e.message}');
      _handleLoginError(e.message);
    } catch (e) {
      debugPrint('❌ UNEXPECTED EXCEPTION: $e');
      _handleLoginError('An unexpected error occurred. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void _handleLoginError(String errorMessage) {
    final normalizedMessage = errorMessage.toLowerCase();

    if (normalizedMessage.contains('user not found') ||
        normalizedMessage.contains('user does not exist')) {
      passwordError.value = 'User not found';
      Utils.showErrorMsg(msg: 'This email is not registered.');
    } else if (normalizedMessage.contains('invalid password') ||
        normalizedMessage.contains('wrong password')) {
      passwordError.value = 'Incorrect password';
      Utils.showErrorMsg(msg: 'The password you entered is incorrect.');
    } else {
      Utils.showErrorMsg(msg: 'Login failed: $errorMessage');
    }
  }
}
