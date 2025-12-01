import 'package:get/get.dart';

class SettingModulesController extends GetxController {
  // Observable for GPS tracking toggle
  final isGPSMandatory = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  @override
  void onReady() {
    super.onReady();
  }

  @override
  void onClose() {
    super.onClose();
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

  /// Get current status text
  String get currentStatusText {
    return isGPSMandatory.value
        ? 'Current Status: GPS Required for Player \nSessions ✅'
        : 'Current Status: GPS Optional for Player \nSessions ⚠️';
  }
}