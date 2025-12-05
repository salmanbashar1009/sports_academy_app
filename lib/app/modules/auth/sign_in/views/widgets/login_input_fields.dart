import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/widgets/remember_and_forgot_pass_row.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_in_controller.dart';

class LoginInputFields extends StatelessWidget {
  const LoginInputFields({
    super.key, required this.controller,
  });

  final SignInController controller;

  @override
  Widget build(BuildContext context) {
    final storage = StorageService();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          icon: Icons.email_outlined,
          hintText: 'roy@roy.com',
          onChanged: (value) {
            controller.email.value = value;
            controller.emailError.value = ''; // Clear error on typing
          },
        ),
        Obx(() {
          if (controller.emailError.value.isEmpty) {
            return SizedBox.shrink();
          }
          return Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              controller.emailError.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red,
              ),
            ),
          );
        }),
        SizedBox(height: 16.h),
        Text(
          'Password',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          icon: Icons.lock_outline,
          hintText: '********',
          onChanged: (value) {
            controller.password.value = value;
            controller.passwordError.value = ''; // Clear error on typing
          },
          obscureText: true,
        ),
        Obx(() {
          if (controller.passwordError.value.isEmpty) {
            return SizedBox.shrink();
          }
          return Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              controller.passwordError.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red,
              ),
            ),
          );
        }),
        SizedBox(height: 16.h,),
        /// remember me and forgot password row
        RememberAndForgotPassRow(controller: controller),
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
          child: Obx(() {
            return Utils.customElevatedButton(
              context: context,
              child: controller.isLoading.value
                  ? SizedBox(
                      height: 20.h,
                      width: 20.w,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.primaryColor,
                        ),
                      ),
                    )
                  : null,
              title: controller.isLoading.value ? null : 'Log in',
              onPressed: controller.isLoading.value
                  ? null
                  : () async {
                await controller.login();
              },
            );
          }),
        ),
      ],
    );
  }
}
