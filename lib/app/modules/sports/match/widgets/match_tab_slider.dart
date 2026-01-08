// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/sports/match/controllers/match_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class MatchTabSlider extends GetView<MatchController> {
  const MatchTabSlider({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.all(4.0),
        margin: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: AppColors.whiteOpacity.withOpacity(0.5),
          borderRadius: BorderRadius.circular(30.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            _buildTab(
              context,
              icon: Icons.calendar_today_outlined,
              label: 'Upcoming\nMatches',
              count: controller.upcomingMatches.length,
              tab: MatchTab.upcoming,
              isSelected: controller.selectedTab.value == MatchTab.upcoming,
              onTap: () => controller.setSelectedTab(MatchTab.upcoming),
            ),
            _buildTab(
              context,
              icon: Icons.emoji_events_outlined,
              label: 'Completed\nMatches',
              count: controller.completedMatches.length,
              tab: MatchTab.completed,
              isSelected: controller.selectedTab.value == MatchTab.completed,
              onTap: () => controller.setSelectedTab(MatchTab.completed),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTab(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int count,
    required MatchTab tab,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final Color backgroundColor = isSelected
        ? AppColors.primaryColor
        : AppColors.transparent;
    final Color contentColor = isSelected
        ? AppColors.textColor
        : AppColors.lightGreyColor;
    final Color countBackgroundColor = isSelected
        ? AppColors.whiteOpacity
        : AppColors.primaryColor;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 40.0.h,
          padding: EdgeInsets.symmetric(horizontal: 10.0.w),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(30.0.r),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 0,
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(icon, color: contentColor, size: 20),
              const SizedBox(width: 4.0),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        color: contentColor,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontSize: 13,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10.0,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: countBackgroundColor,
                  borderRadius: BorderRadius.circular(6.0),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: contentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
