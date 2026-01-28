import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../data/models/home/player_model.dart';

class PlayerProfileCardleader extends StatelessWidget {
  const PlayerProfileCardleader({
    super.key,
    required this.player,
    this.onTap,
    this.position,
    this.trainingAttendance,
    this.matchAttendance,
    this.gymAttendance,
  });

  final Player player;
  final VoidCallback? onTap;
  final int? position;
  final double? trainingAttendance;
  final double? matchAttendance;
  final double? gymAttendance;

  @override
  Widget build(BuildContext context) {
    final colors = [Color(0xFFFFD700), Color(0xFFC0C0C0), Color(0xFFCD7F32)];
    final badgeColor = position != null && position! <= 3
        ? colors[position! - 1]
        : Color(0xFFE8E8E8);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Color.fromARGB(113, 47, 126, 166)),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF2F7FA6).withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: rank badge, name, overall score
            Row(
              children: [
                // Rank badge
                if (position != null)
                  position! <= 3
                      ? Image.asset(
                          position == 1
                              ? 'assets/analytics/rank_1.png'
                              : position == 2
                              ? 'assets/analytics/rank_2.png'
                              : 'assets/analytics/rank_3.png',
                          width: 42.w,
                          height: 42.h,
                        )
                      : Container(
                          width: 42.w,
                          height: 42.h,
                          decoration: BoxDecoration(
                            color: badgeColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: badgeColor.withOpacity(0.3),
                                blurRadius: 6,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              '$position',
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF666666),
                              ),
                            ),
                          ),
                        ),
                SizedBox(width: 12.w),
                // Player avatar
                CircleAvatar(
                  radius: 20.r,
                  backgroundColor: Color(0xFF2F7FA6),
                  backgroundImage:
                      player.imageUrl != null && player.imageUrl!.isNotEmpty
                      ? NetworkImage(player.imageUrl!)
                      : null,
                  child: player.imageUrl == null || player.imageUrl!.isEmpty
                      ? Text(
                          _getInitials(player.name),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 11.sp,
                          ),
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
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E546E),
                        ),
                      ),
                    ],
                  ),
                ),
                // Overall percentage
                Column(
                  children: [
                    Text(
                      '${player.attendance.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2F7FA6),
                      ),
                    ),
                    Text(
                      'Overall',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2F7FA6).withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10.h),
            // Category badges
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: [
                if (trainingAttendance != null)
                  _buildCategoryBadge(
                    'Training',
                    trainingAttendance!,
                    Color(0xFFE5D94D),
                  ),
                if (matchAttendance != null)
                  _buildCategoryBadge(
                    'Matches',
                    matchAttendance!,
                    Color(0xFFB8E6F5),
                  ),
                if (gymAttendance != null)
                  _buildCategoryBadge('Gym', gymAttendance!, Color(0xFFFFC107)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(String label, double percentage, Color bgColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.3),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: bgColor, width: 1),
      ),
      child: Text(
        '$label ${percentage.toStringAsFixed(0)}%',
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w500,
          color: Color(0xFF333333),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
