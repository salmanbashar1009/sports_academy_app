import 'package:bikelog_strive_app/app/modules/auth/verify_account/controllers/verify_account_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';


class OtpTimer extends StatelessWidget {
  const OtpTimer({super.key, required this.controller});

  final VerifyAccountController controller;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentGeometry.center,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "Didn't receive OTP?",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textColor.withAlpha(150)
            ),
          ),

          /// timer or resend button
          Obx(() {
            if (controller.countdown.value == 0) {
              // Show Resend Code button when timer is 0
              return GestureDetector(
                onTap: () {
                  print("🔄 Resend Code button clicked");
                  controller.resendCode();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Resend Code',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              );
            } else {
              // Show timer when counting down
              return RichText(
                text: TextSpan(
                  style: Theme.of(context).textTheme.bodyMedium,
                  children: [
                    TextSpan(
                      text: 'Re-send code in ',
                    ),
                    TextSpan(
                      text: controller.formattedTime,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600
                      ),
                    ),
                  ],
                ),
              );
            }
          }),
        ],
      ),
    );
  }

}
