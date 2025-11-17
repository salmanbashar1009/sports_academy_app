import 'package:get/get.dart';

import '../../../core/services/api_services/api_service.dart';
import '../../../core/services/storage_service/storage_service.dart';
import '../../../routes/app_pages.dart';

class SplashController extends GetxController {
  void checkAndNavigate() {
    Future.delayed(const Duration(seconds: 2), () async {
      final api = ApiService();
      final storage = StorageService();
      final token = await api.getValidToken();

      final seenOnboarding = storage.isOnboardingSeen;

      if (!seenOnboarding) {
        Get.offAllNamed(Routes.onboarding);
      } else {
        if (token != null) {
          Get.offAllNamed(Routes.teamManagementDashboard);
        } else {
          // await api.logout(); // Clear any stale token
          Get.offAllNamed(Routes.signIn);
        }
      }
    });
  }

  // Future<void> _checkAuthAndNavigate() async {
  //   // Wait 2 seconds for splash animation
  //   await Future.delayed(const Duration(seconds: 2));
  //   final api = Get.find<ApiService>();
  //   final token = await api.getValidToken();
  //
  //   if (token != null) {
  //     Get.offAllNamed('/coach');
  //   } else {
  //     await api.logout(); // Clear any stale token
  //     Get.offAllNamed('/login');
  //   }
  //
  // }
}
