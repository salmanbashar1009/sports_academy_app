// ignore_for_file: deprecated_member_use

import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MatchCard extends StatelessWidget {
  final String clubName;
  final String statusLabel;
  final Color statusColor;
  final String dateLabel;
  final String locationLabel;
  final String categoryLabel;
  final String resultLabel;
  final VoidCallback? onTap;
  final String? buttonTitle;
  // final VoidCallback? onView;
  final IconData leadingIcon;
  final Color? buttonColor;

  const MatchCard({
    super.key,
    required this.clubName,
    this.statusLabel = '',
    this.statusColor = AppColors.completedMatchStatusBg,
    required this.dateLabel,
    required this.locationLabel,
    required this.categoryLabel,
    this.resultLabel = '',
    this.onTap,
    this.buttonTitle,
    this.buttonColor,
    // this.onView,
    this.leadingIcon = Icons.sports_cricket,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.grey[100]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    leadingIcon,
                    size: 20.r,
                    color: AppColors.secondaryColor,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    clubName,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textColor,
                    ),
                  ),
                ),
                if (statusLabel.isNotEmpty)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withAlpha(200),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(height: 16.h),

            // Info rows
            _infoRow(text: dateLabel, icon: Icons.calendar_today_rounded),
            _infoRow(text: locationLabel, icon: Icons.location_on_rounded),
            _infoRow(text: categoryLabel, icon: Icons.emoji_events_rounded),

            if (resultLabel.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: 16.h),
                child: Center(
                  child: Text(
                    resultLabel,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
              ),

            // Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor:
                      buttonColor ?? AppColors.secondaryColor.withAlpha(20),
                  foregroundColor: AppColors.secondaryColor,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                ),
                child: Text(
                  buttonTitle ?? 'View & Edit',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow({required String text, IconData? icon, TextStyle? style}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Row(
        children: [
          if (icon != null) Icon(icon, size: 16.r, color: Colors.grey[400]),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style:
                  style ??
                  TextStyle(
                    fontSize: 13.sp,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
