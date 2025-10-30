// Session Card Widget
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UpcomingSessionCard extends StatelessWidget {
  final UpcomingSession session;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const UpcomingSessionCard({
    super.key,
    required this.session,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.strokeColor),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.grey.shade200,
        //     blurRadius: 8,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type and Repeat Info
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: session.typeColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  session.type,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: session.type == 'Training'
                        ? Color(0xFF193CB8)
                        : Color(0xFF016630),
                  ),
                ),
              ),
              if (session.repeatInfo != null) ...[
                const SizedBox(width: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.strokeColor),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    session.repeatInfo!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.greyColor),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Date and Time
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                color: AppColors.greyColor,
                size: 16.r,
              ),
              SizedBox(width: 8.w),
              Text(
                _formatDateTime(session.dateTime),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // Location
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors.greyColor,
                size: 16.r,
              ),
              SizedBox(width: 8.w),
              Text(
                session.location,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
              ),
            ],
          ),
          SizedBox(height: 10.h),

          // Intensity or Competition
          if (session.intensity != null)
            Row(
              children: [
                Icon(Icons.show_chart, color: AppColors.greyColor, size: 16.r),
                SizedBox(width: 8.w),
                Text(
                  'Intensity: ${session.intensity}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
                ),
              ],
            ),
          if (session.competition != null)
            Row(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  color: AppColors.greyColor,
                  size: 16.r,
                ),
                SizedBox(width: 10.w),
                Text(
                  session.competition!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
                ),
              ],
            ),
          const SizedBox(height: 12),

          // Opponent
          if (session.opponent != null)
            Row(
              children: [
                Icon(
                  Icons.people_outline,
                  color: AppColors.greyColor,
                  size: 16.r,
                ),
                SizedBox(width: 8.w),
                Text(
                  'vs ${session.opponent}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
                ),
              ],
            ),
          if (session.opponent != null) const SizedBox(height: 16),

          // Description
          Text(
            session.description,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
          ),
          const SizedBox(height: 20),

          // Action Buttons
          Row(
           spacing: 20.w,
            children: [
              Expanded(
                child: Utils.primaryButton(
                  context: context,
                  title: 'Edit',
                  onTap: onEdit,
                  borderColor: AppColors.strokeColor,
                  backgroundColor: Color(0xFFFFD700).withAlpha(52),
                  textColor: AppColors.textColor,
                  height: 40.h,
                  fontSize: 14.sp,

                ),
              ),
              Expanded(
                child: Utils.primaryButton(
                  context: context,
                  title: 'Delete',
                  onTap: onDelete,
                  borderColor: AppColors.strokeColor,
                  backgroundColor: Color(0xFFE62644).withAlpha(28),
                  textColor: Color(0xFFE62644),
                  height: 40.h,
                  fontSize: 14.sp,

                ),
              ),

            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    String day = days[dateTime.weekday - 1];
    String month = months[dateTime.month - 1];
    String hour = dateTime.hour.toString().padLeft(2, '0');
    String minute = dateTime.minute.toString().padLeft(2, '0');

    return '$day, $month ${dateTime.day} at $hour:$minute';
  }
}
