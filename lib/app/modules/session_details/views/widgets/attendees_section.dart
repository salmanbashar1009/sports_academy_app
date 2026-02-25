import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7F2), // Light peach background
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFFFE4D4), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attendees',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
              ),
              if (onViewAll != null)
                GestureDetector(
                  onTap: onViewAll,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.people_alt_outlined,
                          size: 16.r,
                          color: const Color(0xFF2F7FA6),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'View all',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2F7FA6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 20.h),
          attendanceList.isEmpty
              ? Center(
                  child: Text(
                    'No players attending',
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  ),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(attendanceList.length, (index) {
                      final attendance = attendanceList[index];
                      final firstName =
                          attendance['playerId']?['firstName'] ?? 'Player';
                      final lastName =
                          attendance['playerId']?['lastName'] ?? '';
                      final playerName =
                          '$firstName${lastName.isNotEmpty ? ' ${lastName[0]}.' : ''}';

                      return Padding(
                        padding: EdgeInsets.only(right: 16.w),
                        child: Column(
                          children: [
                            _buildAttendeeAvatar(playerName, index, attendance),
                            SizedBox(height: 8.h),
                            Text(
                              playerName,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildAttendeeAvatar(
    String name,
    int index,
    Map<String, dynamic> attendance,
  ) {
    // Determine attendance status
    final isAttending = attendance['isAttending'];

    return Stack(
      children: [
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFE5E7EB), // Grey background for the icon
          ),
          child: Icon(
            Icons.person_rounded,
            size: 40.r,
            color: const Color(0xFF9CA3AF), // Darker grey for the icon
          ),
        ),
        // Status indicator badge
        Positioned(bottom: 0, right: 0, child: _statusIndicator(isAttending)),
      ],
    );
  }

  Widget _statusIndicator(bool? isAttending) {
    Color bgColor;
    IconData icon;

    if (isAttending == null) {
      bgColor = const Color(0xFFFBBF24); // Yellow/Clock
      icon = Icons.access_time_filled;
    } else if (isAttending == true) {
      bgColor = const Color(0xFF10B981); // Green/Check
      icon = Icons.check_circle;
    } else {
      bgColor = const Color(0xFFEF4444); // Red/Cross
      icon = Icons.cancel;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(icon, size: 18.r, color: bgColor),
    );
  }
}
