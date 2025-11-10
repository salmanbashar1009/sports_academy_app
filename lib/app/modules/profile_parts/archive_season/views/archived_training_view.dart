import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/archive_season_controller.dart';
import 'widgets/warning_show_dialog.dart';

class ArchivedTrainingsScreen extends GetView<ArchiveSeasonController> {
  const ArchivedTrainingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Archive Season \n-Trainings",
          iconPath: 'assets/icons/aboutus.png',
        ),
      ),
      body: Obx(() => SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Archived Trainings - 2025',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 20.h),

              // Training Sessions List
              ...controller.trainingSessions.map((session) => _buildTrainingCard(session)),

              SizedBox(height: 20.h),

              // Restore Button
              SizedBox(
                width: double.infinity,
                child: Utils.primaryButton(
                  context: context,
                  backgroundColor: AppColors.tertiaryColor,
                  radius: 16.r,
                  title: 'Restore Season Data',
                  fontSize: 16.sp,
                  textColor: AppColors.textColor,
                  onTap: () {
                    showRestoreWarningDialog(context);
                  },
                ),
              ),
              SizedBox(height: 12.h),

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
      )),
    );
  }

  Widget _buildTrainingCard(session) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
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
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                session.title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryColor,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'Archive',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Date, Time, Players - Wrapped in Flexible Row
          Row(
            children: [
              Icon(Icons.calendar_today, size: 16.sp, color: AppColors.locationColor),
              SizedBox(width: 6.w),
              Expanded(  // This prevents overflow
                child: Text(
                  '${session.date} • ',
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.access_time, size: 16.sp, color: AppColors.textSecondary),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  '${session.time} • ',
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(Icons.group, size: 16.sp, color: AppColors.textSecondary),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  '${session.players} Players',
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          // Location + Status - This was the main overflow culprit
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on, size: 16.sp, color: AppColors.locationColor),
              SizedBox(width: 6.w),
              Expanded(  // Critical: allows long location names to wrap or truncate
                child: Text(
                  session.location,
                  style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 12.w),
              Icon(Icons.check_circle, size: 16.sp, color: AppColors.completedColor),
              SizedBox(width: 6.w),
              Text(
                'Completed',
                style: TextStyle(fontSize: 14.sp, color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  } }