import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/utils/utils.dart';

class Pagebackground extends StatelessWidget {
  const Pagebackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          height: 290.h,
          decoration: BoxDecoration(
            color: AppColors.secondaryColor,
            image: DecorationImage(
              image: AssetImage(AppImages.bgCircle),
              fit: BoxFit.cover,
            ),
          ),
          child:  Utils.buildAppBarTitle(
            context: context,
            title: 'Profile',
            icon: Icons.bathroom_outlined,
            textColor: AppColors.primaryColor,
          ),
        ),
      ],
    );
  }
}
