import 'package:bikelog_strive_app/app/modules/sign_up/views/widgets/role_dropdown_container.dart';
import 'package:bikelog_strive_app/app/modules/sign_up/views/widgets/sport_dropdown_container.dart';
import 'package:bikelog_strive_app/app/modules/sign_up/views/widgets/team_name_dropdown_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class SignUpInputFields extends StatefulWidget {
  const SignUpInputFields({super.key, required this.controller});

  final SignUpController controller;

  @override
  State<SignUpInputFields> createState() => _SignUpInputFieldsState();
}

class _SignUpInputFieldsState extends State<SignUpInputFields> {
   bool _isPasswordVisible = false;

   bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// role dropdown container
        RoleDropDownContainer(controller: widget.controller),
        SizedBox(height: 20.h),
        /// First and Last name text fields row
        Row(
          spacing: 16.h,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'First Name',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: AppColors.greyColor),
                  ),
                  Utils.customTextField(
                    context: context,
                    icon: Icons.person_outline,
                    hintText: 'Name',
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Last Name',
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: AppColors.greyColor),
                  ),
                  Utils.customTextField(
                    context: context,
                    icon: Icons.person_outline,
                    hintText: 'Name',
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 20.h),
        Text(
          'Email',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          icon: Icons.person_outline,
          hintText: 'roy@roy.com',
        ),
        SizedBox(height: 20.h),
        TeamNameDropDownContainer(controller: widget.controller),
        SizedBox(height: 8.h),
        Text(
          "This selection configures the pitch & lineup format.",
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.greyColor,fontSize: 11.sp),
        ),
        SizedBox(height: 20.h),
        SportDropDownContainer(controller: widget.controller),
        SizedBox(height: 8.h),
        Text(
          "This selection configures the pitch & lineup format.",
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.greyColor,fontSize: 11.sp),
        ),
        SizedBox(height: 20.h,),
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
          icon: Icons.lock_outline,
          hintText: 'Confirm Password',
          obscureText: !_isConfirmPasswordVisible,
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
      ],
    );
  }
}
