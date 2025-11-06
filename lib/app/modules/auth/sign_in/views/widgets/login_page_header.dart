import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_images.dart';


class LoginPageHeader extends StatelessWidget {
  const LoginPageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          AppImages.colorLogo,
          fit: BoxFit.contain,
          width: 97.w,
          height: 35.h,
        ),
        SizedBox(height: 32.h),
        Text(
          'Sign in to your \nAccount',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        SizedBox(height: 12.h),
        Text(
          'Enter your email and password to access your team.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}
