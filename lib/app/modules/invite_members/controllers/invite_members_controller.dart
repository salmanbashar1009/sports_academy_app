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

  var selectedRole = 'Coach'.obs;
  var selectedAccess = 'Coach'.obs;
  var emailController = TextEditingController().obs;
  var isLoading = false.obs;
  var selectedInviteType = 'Team'.obs; // Team or Parents
  var codeCopied = false.obs;

  // Invitation tokens from team
  var teamInvitationToken = ''.obs;
  var parentInviteCode = ''.obs;

  final List<String> roles = [
    'Coach',
    'Player',
    'Selector',
    'KitMan',
    'Stat',
    'StrengthCoach',
  ];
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

      if (authToken == null || authToken.isEmpty) {
        debugPrint('Error: No authentication token found');
        return;
      }

      if (teamId == null || teamId.isEmpty) {
        debugPrint('Error: No team ID found');
        return;
      }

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

        // Extract and save team invitation token
        teamInvitationToken.value = data['invitationToken'] ?? '';

        debugPrint('✅ Team invitation token fetched successfully');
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

      // Get token from secure storage
      final token = await storage.read(key: 'auth_token');

      if (token == null || token.isEmpty) {
        debugPrint('Error: No authentication token found');
        Get.snackbar('Error', 'Authentication failed. Please login again.');
        return false;
      }

      var headers = {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };

      var data = json.encode({"email": email, "role": role.toLowerCase()});

      var dio = Dio();
      var response = await dio.request(
        '${Urls.baseUrl}/team/invite',
        options: Options(method: 'POST', headers: headers),
        data: data,
      );

      if (response.statusCode == 200) {
        debugPrint('Invite sent successfully: ${json.encode(response.data)}');
        return true;
      } else {
        debugPrint('Error: ${response.statusMessage}');
        return false;
      }
    } catch (e) {
      debugPrint('Exception: $e');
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
