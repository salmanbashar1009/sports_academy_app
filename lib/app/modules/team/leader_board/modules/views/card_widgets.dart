import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_images.dart';
import '../../../../../data/models/home/player_model.dart';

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
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x332F7FA6), // #2F7FA633
              Color(0x0D2F7FA6), // #2F7FA60D
            ],
          ),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Row(
              children: [
                Container(
                  height: 60.h,
                  width: 60.h,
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
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        player.name,
                        style: theme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 18.sp,
                          color: AppColors.textColor, // from theme
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        '${player.position} • Active Roster',
                        style: theme.bodyMedium?.copyWith(
                          color: AppColors.greyColor, // from theme
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),

            // Statistics
            _buildStatRow(
              context,
              'Training Attendance',
              '${player.attendance}%',
            ),
            SizedBox(height: 8.h),
            _buildStatRow(context, 'Match Attendance', '${player.attendance}%'),
            SizedBox(height: 8.h),
            _buildStatRow(context, 'Personal Sessions', '14'),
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
