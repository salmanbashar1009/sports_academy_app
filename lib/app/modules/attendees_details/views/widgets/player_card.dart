import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/edit_attendance_dialog.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/player_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_images.dart';
import '../../../../core/utils/utils.dart';



class PlayerCard extends StatelessWidget {
  const PlayerCard({
    super.key,
    // required this.controller,
    // required this.approval,
    // required this.index,
  });

  // final HomeController controller;
  // final Approval approval;
  // final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF9F5), Color(0xFFFFE5D9).withAlpha(78)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 5.h,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: PlayerStatusChip(title: 'Attending'),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 35.h,
                width: 35.h,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryColor, width: 2.w),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(25),
                      spreadRadius: 0.5,
                      blurRadius: 3,
                      offset: Offset(1, 2),
                    ),
                  ],
                  image: DecorationImage(
                    image: AssetImage(AppImages.onboardingFourth),
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'John Wilson',
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: Color(0xFF101828)),
                    ),
                    Text(
                      "jwilson@gmail.com",
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Color(0xFF6A7282)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Utils.primaryButton(
              context: context,
              width: 95.w,
              height: 30.h,
              radius: 100.r,
              borderColor: Color(0xFF1447E6).withAlpha(28),
              child: Row(
                spacing: 8.w,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.edit_note,
                    color: Color(0xFF1447E6),
                    size: 16.r,
                  ),
                  Text(
                    'Edit',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith( color: Color(0xFF1447E6),),
                  ),
                ],
              ),
              onTap: () {
                showEditAttendanceDialog(context);
              },
            ),
          ),
        ],
      ),
    );
  }
}
