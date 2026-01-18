import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../core/constants/app_images.dart';
import '../../../../../../core/utils/utils.dart';
import '../../../../../../data/models/home/player_model.dart';
import '../../../controllers/home_controller.dart';
import 'gradient_progress_bar.dart';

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
    return Container(
      margin: EdgeInsets.only(
        left: 10.w,
        right: 10.w,
        bottom: 15.h,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 16.w,
        vertical: 12.h,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2F7FA6).withAlpha(13),
            Color(0xFF2F7FA6).withAlpha(52),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40.h,
                width: 40.h,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppColors.primaryColor,
                    width: 2.w,
                  ),
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      spreadRadius: 0.5,
                      blurRadius: 3,
                      offset: Offset(1, 2),
                    ),
                  ],
                  image: player.imageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(player.imageUrl!),
                          fit: BoxFit.fill,
                        )
                      : null,
                ),
                child: player.imageUrl == null
                    ? Icon(
                        Icons.person,
                        size: 20.sp,
                        color: Colors.grey.shade400,
                      )
                    : null,
              ),
              SizedBox(width: 16.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    player.position,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Color(0xFF6A7282),
                    ),
                  ),
                ],
              ),
              Spacer(),
              GestureDetector(
                onTap: () {
                  controller.editPlayer(index);
                },
                child: Wrap(
                  spacing: 10.w,
                  runAlignment: WrapAlignment.end,

                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            height: 1.h,
            width: double.infinity,
            color: Color(0xFFF3F4F6),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                'Attendance',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Color(0xFF4A5565),
                ),
              ),
              Spacer(),
              Text(
                '${player.attendance}%',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          GradientProgressBar(controller: controller, index: index),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: Utils.primaryButton(
              context: context,
              backgroundColor: AppColors.secondaryColor,
              radius: 16.r,
              title: 'View Profile',
              fontSize: 16.sp,
              textColor: AppColors.primaryColor,
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }
}
