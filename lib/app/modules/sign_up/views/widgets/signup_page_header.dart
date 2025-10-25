import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SignupPageHeader extends StatelessWidget {
  const SignupPageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 16.h,),
        Text(
          'Register',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        SizedBox(height: 12.h),
        Text(
          'Choose role and complete the form. Players need an invite token from the admin.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}


