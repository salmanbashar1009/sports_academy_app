import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../core/utils/utils.dart';


class StartChatDialog extends StatelessWidget {
  const StartChatDialog({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Start a New Chat',
              style: TextStyle(
                fontSize: 20.sp,
                fontFamily: 'Poppins',
                color: Colors.black,
              ),
            ),
            SizedBox(height: 20.h),
            // Direct Message Button
            Utils.primaryButton(
              context: context,
              title: '🧍‍♂️ Direct Message',
              backgroundColor: AppColors.secondaryColor,
              radius: 16.r,
              height: 47.h,
              width: 327.h,
              onTap: () {
                Navigator.pop(context);
                // Navigate to direct message screen
              },
            ),
            SizedBox(height: 12.h),
            Utils.primaryButton(
              context: context,
              title: '👥 Create Team Group',
              backgroundColor: const Color(0xFF16A34A),
              radius: 16.r,
              height: 47.h,
              width: 327.h,
              onTap: () {
                Navigator.pop(context);
                // Navigate to create team group screen
              },
            ),
            SizedBox(height: 12.h),
            Utils.primaryButton(
              context: context,
              title: '🧢 Management Chats',
              backgroundColor: const Color(0xFFFFD700),
              textColor: AppColors.textColor,
              radius: 16.r,
              height: 47.h,
              width: 327.h,
              onTap: () {
                Navigator.pop(context);
                // Navigate to management chats screen
              },
            ),
            SizedBox(height: 12.h),
            Utils.primaryButton(
              context: context,
              title: 'Cancel',
              backgroundColor: AppColors.primaryColor,
              textColor: AppColors.textColor,
              radius: 16.r,
              height: 47.h,
              width: 327.h,
              borderColor: const Color(0xFFD1D5DC),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}