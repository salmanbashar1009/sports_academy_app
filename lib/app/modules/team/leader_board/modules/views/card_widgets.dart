import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../data/models/home/player_model.dart';
import '../data/models/attendance_model.dart';

class PlayerProfileCardleader extends StatelessWidget {
  const PlayerProfileCardleader({super.key, required this.player, this.onTap});

  final Player player;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x332F7FA6), Color(0x0D2F7FA6)],
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 50.h,
                  width: 50.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 2.w,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    color: Colors.grey.shade200,
                    image: player.imageUrl != null
                        ? DecorationImage(
                            image: NetworkImage(player.imageUrl!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: player.imageUrl == null
                      ? Icon(
                          Icons.person,
                          size: 30.sp,
                          color: Colors.grey.shade400,
                        )
                      : null,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.name,
                        style: theme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        player.position,
                        style: theme.bodySmall?.copyWith(
                          color: AppColors.greyColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            _buildStatRow(context, 'Attendance', '${player.attendance}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.greyColor,
          ),
        ),
        Text(
          value,
          style: theme.titleMedium?.copyWith(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
      ],
    );
  }
}

class AttendancePlayerCard extends StatelessWidget {
  const AttendancePlayerCard({
    super.key,
    required this.record,
    required this.index,
    this.onTap,
  });

  final AttendanceRecord record;
  final int index;
  final VoidCallback? onTap;

  /// Calculate percentage for a stat category
  double _calculatePercentage(int attended, int total) {
    if (total == 0) return 0;
    return (attended / total) * 100;
  }

  /// Get initials from name
  String _getInitials() {
    final parts = record.fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return record.fullName.isNotEmpty ? record.fullName[0].toUpperCase() : 'P';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final overallPercentage = (_calculatePercentage(
      record.overall.attended,
      record.overall.total,
    ));
    final trainingPercentage = (_calculatePercentage(
      record.sessionStats.attended,
      record.sessionStats.total,
    ));
    final matchesPercentage = (_calculatePercentage(
      record.matchStats.attended,
      record.matchStats.total,
    ));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x332F7FA6), Color(0x0D2F7FA6)],
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar with initials
                Container(
                  height: 50.h,
                  width: 50.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 2.w,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                    color: AppColors.primaryColor.withOpacity(0.3),
                  ),
                  child: Center(
                    child: Text(
                      _getInitials(),
                      style: theme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.fullName,
                        style: theme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        record.position ?? 'Player',
                        style: theme.bodySmall?.copyWith(
                          color: AppColors.greyColor,
                        ),
                      ),
                    ],
                  ),
                ),
                // Overall attendance percentage badge
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '${overallPercentage.toStringAsFixed(0)}%',
                    style: theme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            // Training, Matches, Gym stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatLabel(context, 'Training', trainingPercentage),
                _buildStatLabel(context, 'Matches', matchesPercentage),
                _buildStatLabel(context, 'Gym', 0), // Gym not in API yet
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatLabel(
    BuildContext context,
    String label,
    double percentage,
  ) {
    final theme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: theme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: theme.bodySmall?.copyWith(
            color: AppColors.greyColor,
            fontSize: 11.sp,
          ),
        ),
      ],
    );
  }
}
