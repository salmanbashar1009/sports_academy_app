import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_icons.dart';
import '../../../../../core/utils/utils.dart';
import '../../../../../routes/app_pages.dart';
import '../../controllers/forget_password_controller.dart';


class CheckEmailBottomSheet extends StatelessWidget {
   CheckEmailBottomSheet({super.key});
  final controller = Get.find<ForgetPasswordController>();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration:  BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30.r),
          topRight: Radius.circular(30.r),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top indicator
              Container(
                width: 53.w,
                height: 3.h,
                decoration: BoxDecoration(
                  color: AppColors.textColor.withAlpha(55),
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              SizedBox(height: 32.h),

              // Icon
              Image.asset(AppIcons.checkEmail,width: 48.w,height: 48.h,fit: BoxFit.contain,),
              SizedBox(height: 32.h),

              // Title
              Text(
                'Check your email',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 24),

              // Description
              Text(
                'We have Sent a instructions to recover\nyour password to your email',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.greyColor.withAlpha(150),
                  fontWeight: FontWeight.w500
                ),
                textAlign: TextAlign.center,
              ),
               SizedBox(height: 35.h),

              // Done Button
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
                  ),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Utils.customElevatedButton(
                  context: context,
                  radius: 16.r,
                  title: 'Done',
                  // backgroundColor: AppColors.secondaryColor,
                  onPressed: () {
                    Navigator.pop(context);

                    Get.toNamed(
                      Routes.verifyAccount,
                      arguments: controller.email.value,   // <-- Email পাঠানো হচ্ছে
                    );
                  },
                ),
              ),
              SizedBox(height: 32.h,)
            ],
          ),
        ),
      ),
    );
  }
}
