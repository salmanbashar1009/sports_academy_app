import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../controllers/team_management_dashboard_controller.dart';

class CustomBottomNavBar extends StatelessWidget {
  CustomBottomNavBar({super.key, required this.controller});

  final TeamManagementDashboardController controller;

  final List<Map<String, dynamic>> items = [
    {'icon': AppIcons.home, 'label': 'Home'},
    {'icon': AppIcons.calender, 'label': 'Session'},
    {'icon': AppIcons.team, 'label': 'Team'},
    {'icon': AppIcons.stat, 'label': 'Stats'},
    {'icon': AppIcons.profile, 'label': 'Profile'},
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
        margin: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.secondaryColor,
          borderRadius: BorderRadius.circular(40.r),
          border: Border.all(color: AppColors.textColor, width: 0.5.w),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFFBFBFB).withAlpha(26),
              offset: const Offset(0, 6),
              blurRadius: 10.r,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = controller.selectedIndex.value == index;

            return SizedBox(
              width: 55.w,
              child: GestureDetector(
                onTap: () => controller.changeTab(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: EdgeInsets.all(10.r),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Column(
                    // mainAxisSize: MainAxisSize.min,
                    children: [
                      ImageIcon(
                        AssetImage(item['icon']), // Use AssetImage here
                        color: isSelected
                            ? const Color(0xFF989898)
                            : Colors.white,
                        size: 20.r,
                      ),

                      if (isSelected)
                        Text(
                          item['label'],
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 8.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF989898),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      );
    });
  }
}
