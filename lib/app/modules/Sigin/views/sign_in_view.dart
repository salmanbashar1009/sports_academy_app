import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/Sigin/views/widgets/login_input_fields.dart';
import 'package:bikelog_strive_app/app/modules/Sigin/views/widgets/login_with_social_media_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../controllers/sign_in_controller.dart';

class SignInView extends StatelessWidget {
  final SignInController controller = Get.put(SignInController());

  SignInView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 56.h),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                AppImages.colorLogo,
                fit: BoxFit.contain,
                width: 97.w,
                height: 35.h,
              ),
              SizedBox(height: 32.h),
              Text(
                'Sign in to your \nAccount',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              SizedBox(height: 12.h),
              Text(
                'Enter your email and password to access your team.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 24.h),

              SizedBox(height: 16.h),

              ///input fields
              LoginInputFields(),

              /// remember me and forgot password row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(
                    () => Row(
                      children: [
                        Checkbox(
                          value: controller.rememberMe.value,
                          onChanged: (value) =>
                              controller.rememberMe.value = value!,
                          checkColor: AppColors.primaryColor,
                          activeColor: AppColors.secondaryColor,
                          side: BorderSide(
                            color: AppColors.greyColor,
                            width: 1.5.r,
                          ),
                        ),
                        Text(
                          'Remember me',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Text(
                      'Forgot Password?',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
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
                  title: 'Log in',
                  onPressed: () {},
                ),
              ),
              SizedBox(height: 24.h),
              Row(
                spacing: 16.w,
                children: [
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.strokeColor,
                    ),
                  ),
                  Expanded(child: Text('or login with', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.greyColor),)),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.strokeColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              /// log with social media bar
              LoginWithSocialMediaBar(),
              SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () {},
                  child: Text("Don't have an account? Sign Up"),
                ),
              ),
              SizedBox(height: 8),
              Center(
                child: Text(
                  'By signing up, you agree to the Terms of Service and privacy policy',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


