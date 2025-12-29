import 'dart:ui';

import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../routes/app_pages.dart';

class OnboardingFinalPage extends StatelessWidget {
  const OnboardingFinalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.onboardingFourth),
          fit: BoxFit.fill,
        ),
      ),
      child: Column(
        children: [
          Spacer(),
          Padding(
            padding: EdgeInsets.only(right: 70.0),
            child: Image.asset(AppImages.appLogo, width: 230.w, height: 125.h),
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Row(
              children: [
                Expanded(
                  child: buildGestureDetector(
                    context: context,
                    title: 'login',
                    iconPath: AppIcons.loginIcon,
                    onTap: () async {
                      // Mark onboarding as seen if not already
                      final storageService = Get.put(StorageService());
                      await storageService.markOnboardingSeen();
                      Get.offAllNamed(Routes.signIn);
                    },
                  ),
                ),
                SizedBox(width: 50.w),
                Expanded(
                  child: buildGestureDetector(
                    context: context,
                    title: 'Sing Up',
                    iconPath: AppIcons.loginIcon,
                    onTap: () async {
                      final storageService = Get.put(StorageService());
                      await storageService.markOnboardingSeen();
                      Get.toNamed(Routes.signUp);
                    },
                  ),
                ),
                SizedBox(height: 135.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildGestureDetector({
    required BuildContext context,
    required String title,
    required String iconPath,
    required VoidCallback onTap,
  }) {
    {
      return GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 14,
              sigmaY: 14,
            ), // 👈 Adjust blur strength here
            child: Container(
              alignment: Alignment.center,
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(
                  23,
                ), // semi-transparent for glass effect
                borderRadius: BorderRadius.circular(50),
                border: Border.all(
                  color: AppColors.primaryColor.withAlpha(200),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  ImageIcon(
                    AssetImage(iconPath),
                    color: AppColors.primaryColor,
                    size: 24.r,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
  }
}
