import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/verify_account/views/widgets/otp_field.dart';
import 'package:bikelog_strive_app/app/modules/verify_account/views/widgets/otp_timer.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../controllers/verify_account_controller.dart';

class VerifyAccountView extends GetView<VerifyAccountController> {
  const VerifyAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Utils.backButton(context: context, onTap: () => Get.back()),
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),
            Text(
              'Forget Password',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            SizedBox(height: 12.h),
            Text(
              'Please enter your email address to receive the verification code',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: 58.h),
            OtpField(),
            SizedBox(height: 20.h),
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(

                border: Border(
                  bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
                ),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Utils.primaryButton(
                context: context,
                backgroundColor:AppColors.secondaryColor,
                radius: 16.r,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Verify Account",
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.primaryColor,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Icon(Icons.arrow_forward, color: AppColors.primaryColor),
                  ],
                ),
                onTap: (){
                  Get.toNamed(Routes.resetPassword);
                }
              ),
            ),
            SizedBox(height: 20.h),
            OtpTimer(controller: controller),
          ],
        ),
      ),
    );
  }
}
