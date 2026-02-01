import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/reset_password_controller.dart';


class ResetPasswordInputFields extends StatefulWidget {
   const ResetPasswordInputFields({super.key, required this.controller});

   final ResetPasswordController controller;

  @override
  State<ResetPasswordInputFields> createState() => _ResetPasswordInputFieldsState();
}

class _ResetPasswordInputFieldsState extends State<ResetPasswordInputFields> {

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
          controller: widget.controller.passwordController,
          icon: Icons.lock_outline,
          hintText: '************',
          obscureText: !_isPasswordVisible,
          onChanged: (value) {
            widget.controller.validatePassword(value);
            debugPrint("🔒 Password typed: $value");
          },

          suffixIcon: GestureDetector(
            onTap: (){
              setState(() {
                _isPasswordVisible = !_isPasswordVisible;
              });
            },
            child: Icon(_isPasswordVisible ? Icons.visibility_outlined : Icons.visibility_off_outlined,color: AppColors.greyColor.withAlpha(100),size: 16.r),
          ),
        ),
        SizedBox(height: 20.h,),
        Text(
          'Confirm Password',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          controller: widget.controller.confirmPasswordController,
          icon: Icons.lock_outline,
          hintText: 'Confirm Password',
          obscureText: !_isConfirmPasswordVisible,
          onChanged: (value) {
            debugPrint("🔒 Confirm Password typed: $value");
          },
          suffixIcon: GestureDetector(
            onTap: (){
              setState(() {
                _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
              });
            },
            child: Icon(_isConfirmPasswordVisible ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
              color: AppColors.greyColor.withAlpha(100),
              size: 16.r,),
          ),
        ),
        SizedBox(height: 20.h,),
      ],
    );
  }
}
