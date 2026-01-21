import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class LoginPageFooter extends StatelessWidget {
  const LoginPageFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall,
                children: <TextSpan>[
                  TextSpan(text: 'Don’t have an account?'),
                  // TextSpan(
                  //     text: ' Sign Up',
                  //     style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  //         color: AppColors.secondaryColor
                  //     ),
                  //     recognizer: TapGestureRecognizer()..onTap=(){
                  //       Get.toNamed(Routes.signUp);
                  //     }
                  // )
                ],
              ),
            ),
          ),
          SizedBox(height: 16.h),
          Utils.customElevatedButton(
            backgroundColor: AppColors.tertiaryColor,
            child: Text(
              'Sign Up',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.textColor,
              ),
            ),
            context: context,
            // title: 'Sign Up',
            onPressed: () {
              Get.toNamed(Routes.signUp);
            },
          ),
        ],
      ),
    );
  }
}
