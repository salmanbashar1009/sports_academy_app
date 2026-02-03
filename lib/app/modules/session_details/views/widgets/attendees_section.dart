import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';

class AttendeesSectionWidget extends StatelessWidget {
  final List<Map<String, dynamic>> attendanceList;
  final VoidCallback? onViewAll;

  const AttendeesSectionWidget({
    super.key,
    required this.attendanceList,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Players Attending',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textColor,
                ),
              ),
              SizedBox(height: 8.h),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                ...List.generate(
                  attendanceList.length > 4 ? 4 : attendanceList.length,
                  (index) {
                    final attendance = attendanceList[index];
                    final firstName =
                        attendance['playerId']['firstName'] ?? 'Player';
                    final lastName =
                        attendance['playerId']['lastName'] ?? '';
                    final playerName = lastName.isNotEmpty
                        ? '$firstName $lastName'
                        : firstName;
                    return Column(
                      children: [
                        _buildAttendeeAvatar(playerName, index, attendance),
                        SizedBox(height: 8.h),
                        SizedBox(
                          width: 80.w,
                          child: Text(
                            playerName,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textColor,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (attendanceList.length > 4)
                  Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: GestureDetector(
                      onTap: onViewAll,
                      child: Container(
                        width: 56.w,
                        height: 56.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryColor.withOpacity(0.2),
                        ),
                        child: Center(
                          child: Text(
                            '+${attendanceList.length - 4}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attendees',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textColor,
                ),
              ),
              GestureDetector(
                onTap: onViewAll,
                child: Row(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 16.sp,
                      color: AppColors.primaryColor,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'View all',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttendeeAvatar(
    String name,
    int index,
    Map<String, dynamic> attendance,
  ) {
    final colors = [
      const Color(0xFFFF6B6B),
      const Color(0xFFFFD93D),
      const Color(0xFF6BCB77),
      const Color(0xFF4D96FF),
    ];

    final initials = name
        .split(' ')
        .map((e) => e.isNotEmpty ? e[0] : '')
        .join()
        .toUpperCase();

    // Determine attendance status
    final isAttending = attendance['isAttending'];
    String statusIconPath;
    String statusLabel;

    if (isAttending == null) {
      statusIconPath = 'assets/status/pending.svg';
      statusLabel = 'Pending';
    } else if (isAttending == true) {
      statusIconPath = 'assets/status/accepted.svg';
      statusLabel = 'Accepted';
    } else {
      statusIconPath = 'assets/status/denied.svg';
      statusLabel = 'Denied';
    }

    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: Stack(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors[index % colors.length],
            ),
            child: Center(
              child: Text(
                initials.length > 2 ? initials.substring(0, 2) : initials,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          // Status indicator badge - SVG icon
          Positioned(
            bottom: 0,
            right: 0,
            child: SvgPicture.asset(statusIconPath, width: 24.w, height: 24.w),
          ),
        ],
      ),
    );
  }
}
