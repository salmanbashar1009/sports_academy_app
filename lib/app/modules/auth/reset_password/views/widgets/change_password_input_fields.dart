import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/reset_password_controller.dart';

class ChangePasswordInputFields extends StatefulWidget {
  const ChangePasswordInputFields({super.key, required this.controller});

  final ResetPasswordController controller;

  @override
  State<ChangePasswordInputFields> createState() =>
      _ChangePasswordInputFieldsState();
}

class _ChangePasswordInputFieldsState extends State<ChangePasswordInputFields> {
  bool _isCurrentPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Current Password',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          controller: widget.controller.oldPasswordController,
          icon: Icons.lock_outline,
          hintText: '********',
          obscureText: !_isCurrentPasswordVisible,
          onChanged: (value) {
            debugPrint("🔒 Current Password typed: $value");
          },
          suffixIcon: GestureDetector(
            onTap: () {
              setState(() {
                _isCurrentPasswordVisible = !_isCurrentPasswordVisible;
              });
            },
            child: Icon(
              _isCurrentPasswordVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.greyColor.withAlpha(100),
              size: 16.r,
            ),
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          'New Password',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          controller: widget.controller.newPasswordController,
          icon: Icons.lock_outline,
          hintText: '********',
          obscureText: !_isNewPasswordVisible,
          onChanged: (value) {
            widget.controller.validatePassword(value);
            debugPrint("🔒 New Password typed: $value");
          },
          suffixIcon: GestureDetector(
            onTap: () {
              setState(() {
                _isNewPasswordVisible = !_isNewPasswordVisible;
              });
            },
            child: Icon(
              _isNewPasswordVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.greyColor.withAlpha(100),
              size: 16.r,
            ),
          ),
        ),
        SizedBox(height: 20.h),
        Text(
          'Confirm Password',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          controller: widget.controller.confirmNewPasswordController,
          icon: Icons.lock_outline,
          hintText: '********',
          obscureText: !_isConfirmPasswordVisible,
          onChanged: (value) {
            debugPrint("🔒 Confirm Password typed: $value");
          },
          suffixIcon: GestureDetector(
            onTap: () {
              setState(() {
                _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
              });
            },
            child: Icon(
              _isConfirmPasswordVisible
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              color: AppColors.greyColor.withAlpha(100),
              size: 16.r,
            ),
          ),
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}
