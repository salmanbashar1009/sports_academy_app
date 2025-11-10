import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/archive_season_controller.dart';

class ArchivedPlayerStatsScreen extends GetView<ArchiveSeasonController> {
  const ArchivedPlayerStatsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Archived Player \nStats - Season",
          iconPath: 'assets/icons/aboutus.png',
        ),
      ),
      body: Obx(() {
        final stats = controller.seasonStats.value;

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  'Archived Stats - 2025',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textColor,
                  ),
                ),
                SizedBox(height: 20.h),

                // Season Summary Card
                _buildSeasonSummaryCard(stats),

                SizedBox(height: 20.h),

                // Performance Trend Card
                _buildPerformanceTrendCard(stats),

                SizedBox(height: 20.h),

                // Read Only Notice
                Center(
                  child: Text(
                    '📋 Archived Data – Read Only',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textColor,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSeasonSummaryCard(stats) {
    if (stats == null) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Text(
            'Season Summary',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryColor,
            ),
          ),
          SizedBox(height: 16.h),

          // Stats List
          _buildStatRow('Avg Training Attendance: ${stats.avgTrainingAttendance}%'),
          SizedBox(height: 10.h),
          _buildStatRow('Avg Match Attendance: ${stats.avgMatchAttendance}%'),
          SizedBox(height: 10.h),
          _buildStatRow('Top Performer: ${stats.topPerformer}'),
          SizedBox(height: 10.h),
          _buildStatRow('Total Matches: ${stats.totalMatches}'),
          SizedBox(height: 10.h),
          _buildStatRow('Total Trainings: ${stats.totalTrainings}'),
        ],
      ),
    );
  }

  Widget _buildStatRow(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16.sp,
        color: AppColors.textSecondary,
        height: 1.5,
      ),
    );
  }

  Widget _buildPerformanceTrendCard(stats) {
    if (stats == null) return SizedBox.shrink();

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Text(
            'Performance Trend',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryColor,
            ),
          ),
          SizedBox(height: 16.h),

          // Trend Info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '📈',
                style: TextStyle(fontSize: 20.sp),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  stats.performanceTrend,
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}