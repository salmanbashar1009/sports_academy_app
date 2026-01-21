import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/password_validation_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class PasswordInputFields extends StatefulWidget {
  const PasswordInputFields({super.key, required this.controller});

  final SignUpController controller;

  @override
  State<PasswordInputFields> createState() => _PasswordInputFieldsState();
}

class _PasswordInputFieldsState extends State<PasswordInputFields> {
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Set Password',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          icon: Icons.lock_outline,
          hintText: '************',
          obscureText: !_isPasswordVisible,
          controller: widget.controller.passwordController, // ✅ Added
          onChanged: (value) {
            widget.controller.validatePassword(value);
          },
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
        SizedBox(height: 20.h),
        Text(
          'Confirm Password',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          icon: Icons.lock_outline,
          hintText: '************',
          obscureText: !_isConfirmPasswordVisible,
          controller: widget.controller.confirmPasswordController, // ✅ Added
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

        /// Validation Checklist
        Obx(
          () => ValidationItem(
            text: 'Minimum of 8-10 characters',
            isValid: widget.controller.hasMinLength.value,
          ),
        ),
        SizedBox(height: 12),
        Obx(
          () => ValidationItem(
            text: 'At least one uppercase letter',
            isValid: widget.controller.hasUppercase.value,
          ),
        ),
        SizedBox(height: 12),
        Obx(
          () => ValidationItem(
            text: 'At least one lowercase letter',
            isValid: widget.controller.hasLowercase.value,
          ),
        ),
        SizedBox(height: 12),
        Obx(
          () => ValidationItem(
            text: 'At least one number',
            isValid: widget.controller.hasNumber.value,
          ),
        ),
        SizedBox(height: 12),
        Obx(
          () => ValidationItem(
            text: 'At least one special character (e.g., !@#\$%^&*)',
            isValid: widget.controller.hasSpecialChar.value,
          ),
        ),
      ],
    );
  }
}
