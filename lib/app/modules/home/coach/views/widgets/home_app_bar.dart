import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_images.dart';
import '../../../../../routes/app_pages.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 4,
      shadowColor: Colors.black.withAlpha(30),
      surfaceTintColor: Colors.transparent,
      leadingWidth: 0,
      toolbarHeight: 70.h,
      title: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          /// avatar
          GestureDetector(
            onTap: (){
              // Get.toNamed(Routes.profile);
            },
            child: Container(
              height: 40.h,
              width: 40.h,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primaryColor, width: 2.w),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(25),
                    spreadRadius: 0.5,
                    blurRadius: 3,
                    offset: Offset(1, 2),
                  ),
                ],
                image: DecorationImage(
                  image: AssetImage(AppImages.onboardingFourth),
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w,),

          /// title and subtitle
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(AppImages.striveLadies, height: 28.h, width: 155.w),
              Text(
                'Team Management Dashboard',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 9.sp,
                  color: Color(0xFF6A7282),
                ),
              ),
            ],
          ),
          SizedBox(width: 10.w),

          /// add session button only for coach end
          GestureDetector(
            onTap: (){
              Get.toNamed(Routes.addNewSession);
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFC8A9D8), Color(0xFF6F6F6F)],
                ),
                borderRadius: BorderRadius.circular(10.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(25),
                    blurRadius: 4.r,
                    offset: const Offset(1, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(Icons.add, color: Color(0xFF7C6EBD), size: 18.r),
                  Text(
                    'Add Session',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 9.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Flexible(
            child: GestureDetector(
              onTap: () {
                Get.toNamed(Routes.NOTICE_BOARD_MODULES);
              },
              child: Container(
                width: 40.w,
                height: 40.w,
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: Color(0xFFBBBBBC),
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      blurRadius: 4.r,
                      offset: const Offset(1, 2),
                    ),
                  ],
                ),
                child: Image.asset(AppIcons.notice), // notice icon for coach & notification icon for player
              ),
            ),
          ),
        ],
      ),
    );
  }
}
