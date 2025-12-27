import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../routes/app_pages.dart';


class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100.w,
      height: 100.h,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color:AppColors.primaryColor,
            width: 1.1.w,
          ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(28),
                blurRadius: 2,
                offset: const Offset(0, 1),
                spreadRadius: -1
            ),
          ],
          image: DecorationImage(image: AssetImage(AppImages.onboardingThird),fit: BoxFit.cover)
      ),
    );
  }
}