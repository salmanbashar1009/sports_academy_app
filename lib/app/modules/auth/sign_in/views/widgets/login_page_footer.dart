import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';


import '../../../../../core/constants/app_colors.dart';


class LoginPageFooter extends StatelessWidget {
  const LoginPageFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
            child: RichText(text: TextSpan(
                style: Theme.of(context).textTheme.bodySmall,
                children: <TextSpan>[
                  TextSpan(
                      text: 'Don’t have an account?'
                  ),
                  TextSpan(
                      text: ' Sign Up',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.secondaryColor
                      ),
                      recognizer: TapGestureRecognizer()..onTap=(){
                        Get.toNamed(Routes.signUp);
                      }
                  )
                ]
            )),
          ),
          SizedBox(height: 24.h),
          // RichText(
          //     textAlign: TextAlign.center,
          //     text: TextSpan(
          //     style: Theme.of(context).textTheme.bodySmall?.copyWith(
          //         fontWeight: FontWeight.w500
          //     ),
          //     children: <TextSpan>[
          //       TextSpan(
          //           text: 'By signing up, you agree to the'
          //       ),
          //       TextSpan(
          //           text: ' Terms of Service and privacy policy',
          //           style: Theme.of(context).textTheme.bodySmall?.copyWith(
          //               fontWeight: FontWeight.w600
          //           ),
          //           recognizer: TapGestureRecognizer()..onTap = (){
          //             /// navigate to terms of service page
          //           }
          //       )
          //     ]
          // )),
        ],
      ),
    );
  }
}
