import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/onboarding_controller.dart';
import 'widgets/onboarding_page_widget.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
        children: [
          /// onboarding widget view
          PageView.builder(
            controller: controller.pageController,
            onPageChanged: controller.onPageChanged,
            itemCount: controller.pages.length,
            itemBuilder: (context, index) {
              return OnboardingPageWidget(page: controller.pages[index]);
            },
          ),
      
          /// Skip Button
          Positioned(
            top: 24.h,
            right: 20.w,
            child: GestureDetector(
              onTap: controller.skipOnboarding,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 20.h),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Skip',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Icon(
                      Icons.play_arrow,
                      color: AppColors.primaryColor,
                      size: 16.r,
                    ),
                  ],
                ),
              ),
            ),
          ),
      
          // Bottom Section (Indicators + Next Button)
          Positioned(
            left: 0,
            right: 0,
            bottom: 60.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.r),
              child: Row(
                children: [
                  // Page Indicators
                  Obx(
                        () => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        controller.pages.length,
                            (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: EdgeInsets.symmetric(horizontal: 4.w),
                          height: 8.h,
                          width: controller.currentPage.value == index
                              ? 26.w
                              : 8.w,
                          decoration: BoxDecoration(
                            color: controller.currentPage.value == index
                                ? Colors.white
                                : Color(0xFFA2A2A2),
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Spacer(),
                  // Next Button
                  Expanded(
                    child: GestureDetector(
                      onTap: controller.nextPage,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(
                            sigmaX: 14,
                            sigmaY: 14,
                          ), // 👈 Adjust blur strength here
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(
                                23,
                              ), // semi-transparent for glass effect
                              borderRadius: BorderRadius.circular(50),
                              border: Border.all(color: AppColors.primaryColor),
                            ),
                            child: Center(
                              child: Text(
                                'Next',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(color: AppColors.primaryColor),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
  }
}
