import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/widgets/remember_and_forgot_pass_row.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_in_controller.dart';

class LoginInputFields extends StatefulWidget {
  const LoginInputFields({super.key, required this.controller});

  final SignInController controller;

  @override
  State<LoginInputFields> createState() => _LoginInputFieldsState();
}

class _LoginInputFieldsState extends State<LoginInputFields> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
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
          hintText: 'Strive@example.com',
          onChanged: (value) {
            widget.controller.email.value = value;
            widget.controller.emailError.value = ''; // Clear error on typing
          },
        ),
        Obx(() {
          if (widget.controller.emailError.value.isEmpty) {
            return SizedBox.shrink();
          }
          return Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              widget.controller.emailError.value,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.red),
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
            widget.controller.password.value = value;
            widget.controller.passwordError.value = ''; // Clear error on typing
          },
          obscureText: !_isPasswordVisible,
          suffixIcon: GestureDetector(
            onTap: () {
              setState(() {
                _isPasswordVisible = !_isPasswordVisible;
              });
            },
            child: Icon(
              _isPasswordVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.greyColor.withAlpha(100),
              size: 16.r,
            ),
          ),
        ),
        Obx(() {
          if (widget.controller.passwordError.value.isEmpty) {
            return SizedBox.shrink();
          }
          return Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Text(
              widget.controller.passwordError.value,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.red),
            ),
          );
        }),
        SizedBox(height: 16.h),

        /// remember me and forgot password row
        RememberAndForgotPassRow(controller: widget.controller),
        SizedBox(height: 16.h),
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
              child: widget.controller.isLoading.value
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
              title: widget.controller.isLoading.value ? null : 'Log in',
              onPressed: widget.controller.isLoading.value
                  ? null
                  : () async {
                      await widget.controller.login();
                    },
            );
          }),
        ),
        // SizedBox(height: 14.h),
        // Utils.customElevatedButton(
        //   context: context,
        //   backgroundColor: AppColors.completedColor,
        //   title: 'Join as Parents',
        //   onPressed: () {
        //     Get.toNamed(Routes.parentSignIn);
        //   },
        // ),
      ],
    );
  }
}
