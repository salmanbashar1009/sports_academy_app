import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';

class NameAndEmailInputFields extends StatelessWidget {
  const NameAndEmailInputFields({super.key});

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
      ],
    );
  }
}
