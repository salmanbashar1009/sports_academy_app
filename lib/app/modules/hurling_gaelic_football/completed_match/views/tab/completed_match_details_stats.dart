// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/completed_match/views/tab/completed_match_utils/opposition_stats.dart';
import 'package:bikelog_strive_app/app/modules/hurling_gaelic_football/completed_match/views/tab/completed_match_utils/team_stats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';

class CompletedMatchDetailsStats extends StatefulWidget {
  const CompletedMatchDetailsStats({super.key});

  @override
  State<CompletedMatchDetailsStats> createState() =>
      _CompletedMatchDetailsStatsState();
}

class _CompletedMatchDetailsStatsState
    extends State<CompletedMatchDetailsStats> {
  bool isTeamStats = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 16.0.h),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(15.0.r),
          border: Border.all(
            color: AppColors.blackOpacity.withAlpha(40),
            width: 1.0,
          ),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 19.0.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatButton(
                    context: context,
                    icon: 'assets/icons/target_board.png',
                    label: 'Team Stats',
                    onTap: () {
                      setState(() {
                        isTeamStats = true;
                      });
                    },
                    tColor: isTeamStats
                        ? AppColors.primaryColor
                        : AppColors.textColor,
                    bgColor: isTeamStats
                        ? AppColors.secondaryColor
                        : AppColors.primaryColor,
                  ),
                ),
                SizedBox(width: 35.w),
                Expanded(
                  child: _buildStatButton(
                    context: context,
                    icon: 'assets/icons/eye.png',
                    label: 'Opposition \nStats',
                    onTap: () {
                      setState(() {
                        isTeamStats = false;
                      });
                    },
                    tColor: !isTeamStats
                        ? AppColors.primaryColor
                        : AppColors.textColor,
                    bgColor: !isTeamStats
                        ? AppColors.secondaryColor
                        : AppColors.primaryColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            isTeamStats 
              ? const TeamStats() 
              : const OppositionStats(),
          ],
        ),
      ),
    );
  }

  Widget _buildStatButton({
    required BuildContext context,
    String icon = '',
    required String label,
    required VoidCallback onTap,
    required Color tColor,
    required Color? bgColor,
  }) {
    return Utils.primaryButton(
      context: context,
      onTap: onTap,
      backgroundColor: bgColor,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon.isNotEmpty)
            Image.asset(icon, width: 18.r, height: 18.r, color: tColor),
          if (icon.isNotEmpty) SizedBox(width: 8.w),
          Center(
            child: Text(
              textAlign: TextAlign.center,
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}