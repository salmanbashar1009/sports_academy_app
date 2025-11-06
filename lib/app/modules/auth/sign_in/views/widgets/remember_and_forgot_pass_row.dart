import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../controllers/sign_in_controller.dart';

class RememberAndForgotPassRow extends StatelessWidget {
  const RememberAndForgotPassRow({
    super.key,
    required this.controller,
  });

  final SignInController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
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
                  width: 1.5.w,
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
          onTap: () {
            /// navigate to forgot password page
            Get.toNamed(Routes.forgetPassword);
          },
          child: Text(
            'Forgot Password?',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
