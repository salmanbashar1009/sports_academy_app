import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/widgets/login_input_fields.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/widgets/login_page_footer.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/widgets/login_page_header.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/widgets/login_with_social_media_bar.dart';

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
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 56.h),

              /// login page header
              const LoginPageHeader(),

              ///input fields
              LoginInputFields(controller: controller),

              SizedBox(height: 24.h),
              Row(
                spacing: 16.w,
                children: [
                  Expanded(
                    child: Container(height: 1, color: AppColors.strokeColor),
                  ),
                  Expanded(
                    child: Text(
                      'or login with',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.greyColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(height: 1, color: AppColors.strokeColor),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

              /// log with social media bar
              LoginWithSocialMediaBar(),
              SizedBox(height: 16.h),
              LoginPageFooter(),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
