import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/api_services/api_service.dart';
import '../../../data/models/user_profile_model.dart';

class PlayerProfileController extends GetxController {
  final ApiService _api = ApiService();

  final userProfile = Rx<UserProfile?>(null);
  final isLoading = false.obs;
  final errorMessage = ''.obs;
  final isAddingFitnessTest = false.obs;
  final isAddingInjury = false.obs;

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

  Future<bool> addFitnessTestResult({
    required String discipline,
    required String testName,
    required double score,
    required String date,
    required String note,
  }) async {
    try {
      isAddingFitnessTest.value = true;
      errorMessage.value = '';

      debugPrint('📤 Adding fitness test result for player: $playerId');

      final Map<String, dynamic> data = {
        'discipline': discipline,
        'testName': testName,
        'score': score,
        'date': date,
        'note': note,
      };

      final response = await _api.post<Map<String, dynamic>>(
        path: '/profile/$playerId/fitness-tests',
        data: data,
      );

      if (response != null && response['success'] == true) {
        debugPrint('✅ Fitness test result added successfully');

        // Refresh the profile to get updated data
        await fetchUserProfile(playerId);

        return true;
      } else {
        errorMessage.value =
            response?['message'] ?? 'Failed to add fitness test result';
        debugPrint('❌ Error: ${errorMessage.value}');
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error adding fitness test: $e';
      debugPrint('❌ Error adding fitness test: $e');
      return false;
    } finally {
      isAddingFitnessTest.value = false;
    }
  }

  Future<bool> addInjury({
    required String injuryName,
    required String date,
    required String returnDate,
    required String note,
  }) async {
    try {
      isAddingInjury.value = true;
      errorMessage.value = '';

      debugPrint('📤 Adding injury for player: $playerId');

      final Map<String, dynamic> data = {
        'injuryName': injuryName,
        'date': date,
        'returnDate': returnDate,
        'note': note,
      };

      final response = await _api.post<Map<String, dynamic>>(
        path: '/profile/$playerId/injuries',
        data: data,
      );

      if (response != null && response['success'] == true) {
        debugPrint('✅ Injury added successfully');

        // Refresh the profile to get updated data
        await fetchUserProfile(playerId);

        return true;
      } else {
        errorMessage.value = response?['message'] ?? 'Failed to add injury';
        debugPrint('❌ Error: ${errorMessage.value}');
        return false;
      }
    } catch (e) {
      errorMessage.value = 'Error adding injury: $e';
      debugPrint('❌ Error adding injury: $e');
      return false;
    } finally {
      isAddingInjury.value = false;
    }
  }
}
