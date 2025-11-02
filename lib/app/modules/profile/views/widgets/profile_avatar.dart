import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../routes/app_pages.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 100.w,
          height: 100.h,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color:AppColors.primaryColor,
                width: 1.1.w,
              ),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withAlpha(28),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                    spreadRadius: -1
                ),
              ],
              image: DecorationImage(image: AssetImage(AppImages.onboardingThird),fit: BoxFit.cover)
          ),
        ),
        Positioned(
          bottom: 3.h,
          right: 3.w,
          child: Container(
            alignment: Alignment.center,
            width: 32.w,
            height: 32.h,
            padding: EdgeInsets.all(2.r),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFF2F7FA6),
                      Color(0xFF1E546E),
                    ]
                )
            ),
            child: GestureDetector(
              onTap: (){
                Get.toNamed(Routes.profileDetails);
              },
              child: Container(
                width: 30.w,
                height: 30.h,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryColor
                ),
                child: Icon(Icons.edit_outlined,size: 16.r,color: Color(0xFF6C757D),),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
