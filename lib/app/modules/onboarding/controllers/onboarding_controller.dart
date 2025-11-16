import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/onboarding/onboarding_model.dart';
import '../../../routes/app_pages.dart';

class OnboardingController extends GetxController {
  //TODO: Implement OnboardingController

  final PageController pageController = PageController();
  final RxInt currentPage = 0.obs;

  final List<OnboardingPage> pages = [
    OnboardingPage(
      image: AppImages.onboardingFirst,
      title: 'Track sessions, matches, and updates all in one place!',
    ),
    OnboardingPage(
      image: AppImages.onboardingSecond,
      title: 'Organize lineups, attendance, and stats with ease!',
    ),
    OnboardingPage(
      image: AppImages.onboardingThird,
      title: 'Build teamwork, share progress, and achieve more',
    ),
  ];

  void nextPage() {
    if (currentPage.value < pages.length - 1) {
      currentPage.value++;
      pageController.animateToPage(
        currentPage.value,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Navigate to coach or login screen
      Get.toNamed(Routes.onboardingFinalPage);
    }
  }

  void skipOnboarding() {
    Get.toNamed(Routes.onboardingFinalPage);
  }

  void onPageChanged(int page) {
    currentPage.value = page;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
