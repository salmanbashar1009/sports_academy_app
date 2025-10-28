import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../routes/app_pages.dart';

class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DashboardAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 4,
      shadowColor: Colors.black.withAlpha(30),
      surfaceTintColor: Colors.transparent,
      leading: Container(
        height: 40.h,
        width: 40.h,
        margin: EdgeInsets.only(left: 8.w),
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
      // toolbarHeight: 80.h,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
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
            child: Container(
              width: 36.w,
              height: 36.w,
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
              child: Icon(Icons.notifications),
            ),
          ),
        ],
      ),
      centerTitle: false,
      // actions: [
      //
      // ],
      // actionsPadding: EdgeInsets.only(right: 8.w),
    );
  }
  // 👇 Required property to tell Scaffold the app bar height
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
