import 'package:bikelog_strive_app/app/modules/auth/forget_password/views/widgets/check_email_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';
import '../controllers/forget_password_controller.dart';

class ForgetPasswordView extends GetView<ForgetPasswordController> {
  const ForgetPasswordView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Utils.backButton(context: context),
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding:  EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 16.h,),
              Text(
                'Forget Password',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              SizedBox(height: 12.h),
              Text(
                'Please enter your email address to receive the verification code',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 24.h),
              Obx(() => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Utils.customTextField(
                    context: context,
                    icon: Icons.email_outlined,
                    hintText: 'Strive@example.com',
                    onChanged: (v) => controller.email.value = v,
                  ),
                  if (controller.emailError.value.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 8.h, left: 16.w),
                      child: Text(
                        controller.emailError.value,
                        style: TextStyle(
                          color: Colors.red,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                ],
              )),
              SizedBox(height: 24.h),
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
                  title: 'Send Code',
                  radius: 16.r,
                  // backgroundColor: AppColors.secondaryColor,
                  onPressed: () async {
                    // Validate email first
                    if (controller.email.value.isEmpty) {
                      controller.emailError.value = 'Email is required';
                      return;
                    }
                    
                    // Clear error and send OTP
                    controller.emailError.value = '';
                    await controller.sendOtp();
                    
                    // Show bottom sheet only if email is valid
                    if (controller.emailError.value.isEmpty) {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        // backgroundColor: Colors.transparent,
                        builder: (context) => CheckEmailBottomSheet(),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
