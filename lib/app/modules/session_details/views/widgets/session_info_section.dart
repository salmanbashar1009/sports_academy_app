import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';

class SessionInfoSection extends StatelessWidget {
  final Map<String, dynamic> sessionData;

  const SessionInfoSection({super.key, required this.sessionData});

  String formatDateTime(String dateTimeString) {
    try {
      if (dateTimeString.isEmpty) return 'TBD';
      final dateTime = DateTime.parse(dateTimeString);
      // Format: "Fri, May 10, 9:00 AM"
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final months = [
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

      final dayName =
          days[dateTime.weekday - 1]; // Fix: weekday is 1-7 (Mon-Sun)
      final monthName = months[dateTime.month - 1];
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');

      return '$dayName, $monthName ${dateTime.day}, $hour:$minute $period';
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationName =
        sessionData['locationName'] ??
        'Field A, Stadium'; // Added fallback to match figma example
    final intensity = sessionData['intensity'] ?? 'High';
    final datetime = sessionData['datetime'] ?? '';
    final coach =
        sessionData['coach'] ??
        'Mike Roberts'; // Added fallback to match figma example

    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        children: [
          _buildInfoRow('Date:', formatDateTime(datetime)),
          SizedBox(height: 16.h),
          _buildInfoRow('Coach:', coach),
          SizedBox(height: 16.h),
          _buildInfoRow('Intensity:', _getIntensityLabel(intensity.toString())),
          SizedBox(height: 16.h),
          _buildInfoRow('Location:', locationName),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80.w,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              color: AppColors.textColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w500,
              color: AppColors.greyColor,
            ),
          ),
        ),
      ],
    );
  }

  String _getIntensityLabel(String intensity) {
    if (intensity.isEmpty) return 'High';
    return intensity.capitalizeFirst ?? intensity;
  }
}
