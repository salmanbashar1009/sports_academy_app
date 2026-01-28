import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../data/models/home/player_model.dart';
import '../../../controllers/home_controller.dart';

class TeamRoasterCard extends StatelessWidget {
  const TeamRoasterCard({
    super.key,
    required this.player,
    required this.controller,
    required this.index,
    required this.onTap,
  });

  final Player player;
  final HomeController controller;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final position = index + 1;
    final colors = [Color(0xFFFFD700), Color(0xFFC0C0C0), Color(0xFFCD7F32)];
    final badgeColor = position <= 3 ? colors[position - 1] : Color(0xFFE8E8E8);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 0.w, vertical: 4.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Color.fromARGB(113, 47, 126, 166)),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF2F7FA6).withOpacity(0.08),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: rank badge, avatar, name, overall %
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Rank badge
                position <= 3
                    ? Image.asset(
                        position == 1
                            ? 'assets/analytics/rank_1.png'
                            : position == 2
                            ? 'assets/analytics/rank_2.png'
                            : 'assets/analytics/rank_3.png',
                        width: 32.w,
                        height: 32.w,
                        fit: BoxFit.contain,
                      )
                    : Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: badgeColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: badgeColor.withOpacity(0.2),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            '$position',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF666666),
                            ),
                          ),
                        ),
                      ),
                SizedBox(width: 8.w),
                // Player avatar
                CircleAvatar(
                  radius: 16.r,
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
                            fontSize: 10.sp,
                          ),
                        )
                      : null,
                ),
                SizedBox(width: 8.w),
                // Player name (expanded)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.name,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E546E),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Overall percentage (right side)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${player.attendance.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2F7FA6),
                      ),
                    ),
                    Text(
                      'Overall',
                      style: TextStyle(
                        fontSize: 8.sp,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF2F7FA6).withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 8.h),
            // Category badges
            Wrap(
              spacing: 6.w,
              runSpacing: 4.h,
              children: [
                _buildCategoryBadge(
                  'Training',
                  player.attendance * 0.95,
                  Color(0xFFE5D94D),
                ),
                _buildCategoryBadge(
                  'Matches',
                  player.attendance * 0.92,
                  Color(0xFFB8E6F5),
                ),
                _buildCategoryBadge(
                  'Gym',
                  player.attendance * 0.88,
                  Color(0xFFFFC107),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            // View Profile Button
            SizedBox(
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(8.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 6.h),
                    decoration: BoxDecoration(
                      color: Color(0xFF2F7FA6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: Color(0xFF2F7FA6).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'View Profile',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2F7FA6),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBadge(String label, double percentage, Color bgColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bgColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: bgColor, width: 0.8),
      ),
      child: Text(
        '$label ${percentage.toStringAsFixed(0)}%',
        style: TextStyle(
          fontSize: 10.sp,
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
