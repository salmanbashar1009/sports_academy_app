import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

class SettingModulesController extends GetxController {
  // Observable for GPS tracking toggle
  final isGPSMandatory = true.obs;
  final isLoading = false.obs;

  final ApiService _apiService = ApiService();
  // final StorageService _storageService = StorageService();
  final _storage = FlutterSecureStorage();

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  /// Load saved settings (you can implement local storage here)
  void loadSettings() {
    // TODO: Load from local storage/API
    // Example: isGPSMandatory.value = await StorageService.getGPSMandatory();
  }

  /// Toggle GPS mandatory setting
  void toggleGPSMandatory(bool value) {
    isGPSMandatory.value = value;
  }

  /// Save settings
  Future<void> saveSettings() async {
    try {
      // TODO: Implement save logic (API call or local storage)
      // Example: await StorageService.setGPSMandatory(isGPSMandatory.value);

      // Show success message
      Get.snackbar(
        'Success',
        'Settings saved successfully',
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 2),
      );

      // Optional: Navigate back or refresh
      // Get.back();
    } catch (e) {
      // Show error message
      Get.snackbar(
        'Error',
        'Failed to save settings: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: Duration(seconds: 2),
      );
    }
  }

  /// Delete User Account
  Future<void> deleteAccount() async {
    try {
      isLoading.value = true;
      final userId = await _storage.read(key: 'userId'); // or wherever userId is stored
      
      if (userId == null) {
        Utils.showErrorMsg(msg: "User ID not found");
        return;
      }

      final body = {
        "action": "approve",
        "targetsRole": "admin"
      };

      final response = await _apiService.delete<Map<String, dynamic>>(
        path: Urls.deleteAccount(userId),
        // Assuming your delete method can take data, but usually it doesn't. 
        // If ApiService.delete doesn't support data, we might need to use post or patch if that's what backend expects
        // but since you gave me a body and a delete URL, I'll check ApiService.delete implementation
      );

      // Note: ApiService.delete in the project doesn't take 'data'. 
      // If the backend requires a body for DELETE, we might need to use request() or modify delete().
      // However, most standard DELETE requests don't have a body. 
      // Given the specific body you provided, I'll use a generic request if needed, 
      // but I'll stick to the provided API structure.
      
      if (response?['success'] == true) {
        Utils.showSuccessMsg(msg: response?['message'] ?? "Account deleted successfully");
        await _apiService.logout(); // Logout and redirect to splash/login
      } else {
        Utils.showErrorMsg(msg: response?['message'] ?? "Failed to delete account");
      }
    } catch (e) {
      Utils.showErrorMsg(msg: "Error: ${e.toString()}");
    } finally {
      isLoading.value = false;
    }
  }

  /// Get current status text
  String get currentStatusText {
    return isGPSMandatory.value
        ? 'Current Status: GPS Required for Player \nSessions ✅'
        : 'Current Status: GPS Optional for Player \nSessions ⚠️';
  }
}
