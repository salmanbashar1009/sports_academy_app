import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_services/api_service.dart';
import '../../../data/models/user_profile_model.dart';

class PlayerProfileController extends GetxController {
  final ApiService _api = ApiService();

  final userProfile = Rx<UserProfile?>(null);
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  String playerId = '';

  @override
  void onInit() {
    super.onInit();
    // Extract playerId from route parameters
    playerId = Get.parameters['playerId'] ?? '';
    debugPrint('🔍 PlayerProfileController - playerId from route: "$playerId"');
  }

  Future<void> fetchUserProfile(String userId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      debugPrint('📋 Fetching user profile for ID: $userId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/user/$userId',
      );

      if (response != null && response['data'] != null) {
        userProfile.value = UserProfile.fromJson(response['data']);
        debugPrint(
          '✅ User profile fetched successfully: ${userProfile.value?.firstName} ${userProfile.value?.lastName}',
        );
      } else {
        errorMessage.value = 'Failed to fetch user profile';
        debugPrint('❌ No data received from API');
      }
    } catch (e) {
      errorMessage.value = 'Error fetching profile: $e';
      debugPrint('❌ Error fetching user profile: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
