import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/constants/app_colors.dart';

class EventCardWidget extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String time;
  final String location;
  final VoidCallback onTap;
  final Color textColor;
  final String? sessionType; // Add session type parameter

  const EventCardWidget({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.time,
    required this.location,
    required this.onTap,
    this.textColor = Colors.black,
    this.sessionType,
  });

  /// Get appropriate icon based on session type
  IconData _getSessionIcon() {
    switch (sessionType?.toLowerCase()) {
      case 'training':
        return Icons.fitness_center;
      case 'match':
        return Icons.emoji_events;
      case 'gym':
        return Icons.sports_gymnastics;
      default:
        return icon;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD6A780), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFD6A780).withAlpha(20),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon
            Icon(_getSessionIcon(), color: AppColors.textColor, size: 20.sp),
            const SizedBox(width: 12),

            // Title
            Expanded(
              flex: 2,
              child: Text(
                title,
                style: TextStyle(
                  color: AppColors.textColor,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Time
            Expanded(
              flex: 2,
              child: Text(
                time,
                style: TextStyle(
                  color: AppColors.textColor,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Location
            Expanded(
              flex: 2,
              child: Text(
                location,
                style: TextStyle(
                  color: AppColors.textColor,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Arrow
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              color: AppColors.textColor,
              size: 14.sp,
            ),
          ],
        ),
      ),
    );
  }
}
