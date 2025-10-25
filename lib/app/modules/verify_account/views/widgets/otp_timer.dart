import 'package:bikelog_strive_app/app/modules/verify_account/controllers/verify_account_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';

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
            "Didn't receive OTP",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textColor.withAlpha(150)
            ),
          ),

          /// timer
          Obx(() {
            final isActive = controller.countdown.value > 0;

            return GestureDetector(
              onTap: controller.resendCode,
              child: RichText(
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
              ),
            );
          }),
        ],
      ),
    );
  }
}
