import 'package:bikelog_strive_app/app/modules/auth/sign_up/controllers/sign_up_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';

class NameAndEmailInputFields extends StatelessWidget {
  const NameAndEmailInputFields({super.key, required this.controller});

  final SignUpController controller; // ✅ Added this parameter

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 16.h,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'First Name',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
                  ),
                  Utils.customTextField(
                    context: context,
                    icon: Icons.person_outline,
                    hintText: 'Name',
                    controller: controller.firstNameController, // ✅ Added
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
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: AppColors.greyColor),
                  ),
                  Utils.customTextField(
                    context: context,
                    icon: Icons.person_outline,
                    hintText: 'Name',
                    controller: controller.lastNameController, // ✅ Added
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
          icon: Icons.email_outlined, // ✅ Changed icon
          hintText: 'Strive@example.com',
          controller: controller.emailController, // ✅ Added
        ),
        SizedBox(height: 20.h),
      ],
    );
  }
}
