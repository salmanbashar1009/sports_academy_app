import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import '../../../core/urls/urls.dart';

class InviteMembersController extends GetxController {
  // Implement InviteMembersController

  var selectedRole = 'Management Members'.obs;
  var selectedAccess = 'Coach'.obs;
  var emailController = TextEditingController().obs;
  var isLoading = false.obs;
  var selectedInviteType = 'Team'.obs; // Team or Parents
  var codeCopied = false.obs;

  // Invitation tokens from team
  var teamInvitationToken = ''.obs;
  var parentInviteCode = ''.obs;

  final List<String> roles = ['Management Members', 'Player'];
  final storage = const FlutterSecureStorage();

  /// tab bar state managers
  var tabBarSelectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchInvitationTokens();
  }

  void onTabSelected(int index) {
    tabBarSelectedIndex.value = index;
    debugPrint('Selected Invite Mebmer Tab: $index');
  }

  String get currentInviteCode => selectedInviteType.value == 'Team'
      ? teamInvitationToken.value
      : parentInviteCode.value;

  /// Fetch invitation tokens from admin login/user profile
  Future<void> fetchInvitationTokens() async {
    try {
      // Get token from secure storage
      final authToken = await storage.read(key: 'auth_token');
      final teamId = await storage.read(key: 'teamId');

      // Try to get invitation token from storage first (saved during login)
      final storedToken = await storage.read(key: 'invitationToken');

      if (storedToken != null && storedToken.isNotEmpty) {
        teamInvitationToken.value = storedToken;
        debugPrint('✅ Team invitation token loaded from storage: $storedToken');
      }

      if (authToken == null || authToken.isEmpty) {
        debugPrint('Error: No authentication token found');
        return;
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('Error: No team ID found');
        return;
      }

      // If we already have the token from storage, we might not need to fetch it again immediately,
      // but it's good practice to refresh it if needed.
      // However, per user request "response theke ... dekhabe", showing the stored one is priority.
      // We will still fetch to ensure it's up to date, but the UI should populate instantly.

      var headers = {
        'Authorization': 'Bearer $authToken',
        'Content-Type': 'application/json',
      };

      var dio = Dio();
      var response = await dio.request(
        '${Urls.baseUrl}/team/$teamId',
        options: Options(method: 'GET', headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data['team'];
        debugPrint('API Response Data: $data'); // Debug: Inspect full response

        // Extract and save team invitation token
        final newToken = data['invitationToken'] ?? '';
        teamInvitationToken.value = newToken;

        // Update storage with fresh token
        if (newToken.isNotEmpty) {
          await storage.write(key: 'invitationToken', value: newToken);
        }

        debugPrint('✅ Team invitation token fetched & updated successfully');
        debugPrint('Team Token: ${teamInvitationToken.value}');
      } else {
        debugPrint('Error fetching tokens: ${response.statusMessage}');
      }
    } catch (e) {
      debugPrint('Exception while fetching tokens: $e');
    }
  }

  /// Get current team token
  String get currentTeamToken => teamInvitationToken.value;

  Future<void> copyToClipboard() async {
    await Clipboard.setData(ClipboardData(text: currentInviteCode));
    codeCopied.value = true;
    Future.delayed(Duration(seconds: 2), () {
      codeCopied.value = false;
    });
    Get.snackbar(
      'Success',
      'Code copied to clipboard!',
      duration: Duration(seconds: 2),
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> shareInviteCode() async {
    final message =
        'Join our team with this code: $currentInviteCode\n\nInstall the app and use this code to join.';
    await Share.share(message);
  }

  /// API call to send invite
  Future<bool> sendInvite({required String email, required String role}) async {
    try {
      isLoading.value = true;

      // Get token and teamId from secure storage
      final token = await storage.read(key: 'auth_token');
      final teamId = await storage.read(key: 'teamId');

      if (token == null || token.isEmpty) {
        debugPrint('Error: No authentication token found');
        Get.snackbar('Error', 'Authentication failed. Please login again.');
        return false;
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('Error: No team ID found');
        Get.snackbar('Error', 'Team ID not found. Please log in again.');
        return false;
      }

      var headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      // Payload expects lowercase roles: "player" | "coach"
      final apiRole = (role == 'Management Members')
          ? 'coach'
          : role.toLowerCase();

      var data = json.encode({"email": email, "role": apiRole});

      var dio = Dio();
      final url = '${Urls.baseUrl}${Urls.inviteMember(teamId)}';
      debugPrint('🚀 Sending invite to: $url');
      debugPrint('📦 Payload: $data');

      var response = await dio.request(
        url,
        options: Options(method: 'POST', headers: headers),
        data: data,
      );

      if (response.statusCode == 200) {
        debugPrint('✅ Invite sent successfully: ${json.encode(response.data)}');
        return true;
      } else {
        debugPrint('❌ Error: ${response.statusMessage}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Exception while sending invite: $e');
      if (e is DioException) {
        debugPrint('Dio Error Detail: ${e.response?.data}');
        final errorMsg =
            e.response?.data['message'] ?? 'Failed to send invitation';
        Get.snackbar('Error', errorMsg);
      }
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.value.dispose();
    super.onClose();
  }
}
