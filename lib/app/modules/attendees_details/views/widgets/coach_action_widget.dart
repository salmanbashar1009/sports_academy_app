import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/utils.dart';

class CoachActionsWidget extends StatelessWidget {
  final VoidCallback? onSendReminders;
  final VoidCallback? onExportCsv;

  const CoachActionsWidget({super.key, this.onSendReminders, this.onExportCsv});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.h, vertical: 24.h),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF9F5), Color(0xFFFFE5D9).withAlpha(78)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Coach Actions',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Utils.primaryButton(
                context: context,
                title: 'Send Reminders',
                backgroundColor: AppColors.secondaryColor,
                width: 135.w,
                height: 40.h,
                fontSize: 14.sp,
                radius: 6.r
              ),
              SizedBox(width: 10.w),
              Utils.primaryButton(
                  context: context,
                  title: 'Export . CSV',
                  textColor: Colors.black,
                  borderColor: Colors.transparent,
                  width: 135.w,
                  height: 40.h,
                  fontSize: 14.sp,
                  radius: 6.r
              ),
            ],
          ),
          SizedBox(height: 28.h),
          RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.black,
                height: 1.5,
              ),
              children: [
                TextSpan(
                  text: 'Note: ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600,color: Colors.black),
                ),
                TextSpan(
                  text:
                      'Reminders will be sent to players with Pending status.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w400,color: Colors.black),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
