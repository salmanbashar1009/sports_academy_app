import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/Sigin/views/widgets/login_input_fields.dart';
import 'package:bikelog_strive_app/app/modules/Sigin/views/widgets/login_page_footer.dart';
import 'package:bikelog_strive_app/app/modules/Sigin/views/widgets/login_with_social_media_bar.dart';
import 'package:bikelog_strive_app/app/modules/Sigin/views/widgets/remember_and_forgot_pass_row.dart';
import 'package:flutter/gestures.dart';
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
              LoginInputFields(controller: controller,),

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
              SizedBox(height: 16.h),
              const LoginPageFooter(),

            ],
          ),
        ),
      ),
    );
  }
}



