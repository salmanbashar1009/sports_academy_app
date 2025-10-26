// Individual Onboarding Page Widget
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/onboarding/onboarding_model.dart';

class OnboardingPageWidget extends StatelessWidget {
  final OnboardingPage page;

  const OnboardingPageWidget({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(page.image), fit: BoxFit.fill),
      ),
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        color: AppColors.blackOpacity.withAlpha(102),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
           Image.asset(AppImages.appLogo,fit: BoxFit.contain,width: 250.w,height: 150.h,),
            SizedBox(height: 56.h,),
            Text(
              page.title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.primaryColor,
                fontSize: 30.sp,
              ),
            ),
            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
}
