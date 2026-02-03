import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';

class SessionInfoSection extends StatelessWidget {
  final Map<String, dynamic> sessionData;

  const SessionInfoSection({super.key, required this.sessionData});

  String formatDateTime(String dateTimeString) {
    try {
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

      final dayName = days[dateTime.weekday % 7];
      final monthName = months[dateTime.month - 1];
      final period = dateTime.hour >= 12 ? 'PM' : 'AM';
      final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
      final minute = dateTime.minute.toString().padLeft(2, '0');

      return '$dayName, $monthName ${dateTime.day}, $hour:$minute $period';
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationName = sessionData['locationName'] ?? 'Unknown Location';
    final intensity = sessionData['intensity'] ?? 'medium';
    final datetime = sessionData['datetime'] ?? '';
    final durationInMinutes = sessionData['durationInMinutes'] ?? 0;
    final isRepeat = sessionData['isRepeat'] ?? false;
    final repeatDates = sessionData['repeatDates'] as List? ?? [];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        children: [
          _buildInfoRow('Date:', formatDateTime(datetime)),
          SizedBox(height: 12.h),
          _buildInfoRow('Duration:', '$durationInMinutes minutes'),
          SizedBox(height: 12.h),
          _buildInfoRow('Coach:', 'Coach Name'), // Get from creator data
          SizedBox(height: 12.h),
          _buildInfoRow('Intensity:', _getIntensityLabel(intensity)),
          SizedBox(height: 12.h),
          _buildInfoRow('Location:', locationName),
          if (isRepeat) ...[
            SizedBox(height: 12.h),
            _buildInfoRow('Repeat:', 'Yes (${repeatDates.length} sessions)'),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90.w,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textColor,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.greyColor,
            ),
          ),
        ),
      ],
    );
  }

  String _getIntensityLabel(String intensity) {
    switch (intensity.toLowerCase()) {
      case 'low':
        return 'Low';
      case 'medium':
        return 'Medium';
      case 'high':
        return 'High';
      default:
        return intensity;
    }
  }
}
