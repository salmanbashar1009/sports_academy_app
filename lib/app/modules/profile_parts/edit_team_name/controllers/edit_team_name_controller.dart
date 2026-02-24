import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

class EditTeamNameController extends GetxController {
  final teamNameController = TextEditingController();
  final isLoading = false.obs;
  final storageService = StorageService();
  final apiService = ApiService();
  final secureStorage = const FlutterSecureStorage();

  @override
  void onInit() {
    super.onInit();
  }

  void setInitialTeamName(String name) {
    teamNameController.text = name;
  }

  Future<void> updateTeamName() async {
    final name = teamNameController.text.trim();
    if (name.isEmpty) {
      Get.snackbar('Error', 'Team name cannot be empty');
      return;
    }

    isLoading.value = true;
    try {
      final teamId = storageService.teamId;
      final token = await secureStorage.read(key: 'accessToken');

      if (teamId == null || teamId.isEmpty) {
        Get.snackbar('Error', 'Team ID not found. Please log in again.');
        return;
      }

      final response = await apiService.put(
        path: Urls.updateTeam(teamId),
        token: token,
        data: {"teamName": name, "regenerateInvitationToken": false},
      );

      debugPrint('✅ Update Team Response: $response');

      // Update local storage so profile view reflects changes immediately
      await secureStorage.write(key: 'teamName', value: name);

      // Refresh profile controller to sync everything
      if (Get.isRegistered<ProfileController>()) {
        final profileCtrl = Get.find<ProfileController>();
        await profileCtrl.refreshProfile();
      }

      Get.back();
      Get.snackbar('Success', 'Team name updated to "$name"');
    } catch (e) {
      debugPrint('❌ Error updating team name: $e');
      Get.snackbar('Error', 'Failed to update team name: $e');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    teamNameController.dispose();
    super.onClose();
  }
}
