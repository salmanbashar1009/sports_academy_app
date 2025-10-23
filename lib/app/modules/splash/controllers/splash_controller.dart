import 'package:get/get.dart';

import '../../../routes/app_pages.dart';

class SplashController extends GetxController {
  void navigateToHome() {
    Future.delayed(const Duration(seconds:2), () {
      Get.offNamed(Routes.onboarding);
    });
  }
}
