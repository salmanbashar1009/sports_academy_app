import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../../../core/urls/urls.dart';

class InviteMembersController extends GetxController {
  // Implement InviteMembersController

  var selectedRole = 'Coach'.obs;
  var selectedAccess = 'Coach'.obs;
  var emailController = TextEditingController().obs;
  var isLoading = false.obs;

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

  void onTabSelected(int index) {
    tabBarSelectedIndex.value = index;
    debugPrint('Selected Invite Mebmer Tab: $index');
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
