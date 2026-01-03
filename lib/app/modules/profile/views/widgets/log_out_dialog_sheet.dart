import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class LogOutDialogSheet extends StatelessWidget {
  const LogOutDialogSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7.r)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: EdgeInsets.all(8.r),
              child: GestureDetector(
                onTap: () {
                  Get.back();
                },
                child: Icon(Icons.close),
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 12.h),
            child: Column(
              children: [
                Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: Color(0xFF2F7FA6).withAlpha(28),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF000000).withAlpha(12),
                        blurRadius: 6.r,
                        spreadRadius: 0.r,
                        offset: Offset(0.w, 4.h),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.info_outline,
                    size: 20.r,
                    color: Color(0xFF2F7FA6),
                  ),
                ),
                SizedBox(height: 16.r),

                // Title
                Text(
                  'Log out',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 20.h),

                // Message
                Text(
                  'Do you want to logout your profile?',
                  textAlign: TextAlign.center,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 24.h),
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: Utils.primaryButton(
                        context: context,
                        title: 'Yes',
                        textColor: AppColors.secondaryColor,
                        borderColor: AppColors.secondaryColor,
                        radius: 8.r,
                        onTap: () async {
                          await ApiService().logout();
                          Get.back();
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Utils.primaryButton(
                        context: context,
                        title: 'No',
                        backgroundColor: AppColors.secondaryColor,
                        radius: 8.r,
                        onTap: (){
                          Get.back();
                        }
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
