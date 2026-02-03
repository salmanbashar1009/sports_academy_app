import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';

import '../controllers/session_details_controller.dart';
import 'widgets/attendees_section.dart';
import 'widgets/media_section.dart';
import 'widgets/notes_instructions_section.dart';
import 'widgets/session_info_section.dart';

class SessionDetailsView extends GetView<SessionDetailsController> {
  const SessionDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () {
          if (controller.isLoading.value) {
            return Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryColor,
              ),
            );
          }

          if (controller.error.value != null) {
            return Center(
              child: Text(
                controller.error.value ?? 'An error occurred',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textColor,
                ),
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // App Bar
                Utils.buildAppBarTitle(
                  context: context,
                  title: controller.getSessionTypeWithRecovery(),
                  textColor: AppColors.secondaryColor,
                  backgroundColor: AppColors.primaryColor,
                  iconPath: AppIcons.profileHeaderIcon,
                  elevation: 0,
                ),
                SizedBox(height: 16.h),

                // Session Info Section
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  padding: EdgeInsets.all(12.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: const Color(0xFFE0E0E0),
                    ),
                  ),
                  child: SessionInfoSection(
                    sessionData: controller.sessionData,
                  ),
                ),
                SizedBox(height: 20.h),

                // Attendees Section
                AttendeesSectionWidget(
                  attendanceList: controller.attendanceList,
                  onViewAll: () {
                    // TODO: Navigate to attendees list view
                  },
                ),
                SizedBox(height: 20.h),

                // Notes Section
                NotesInstructionsSection(
                  notes: controller.sessionData['note'] ?? '',
                ),
                SizedBox(height: 20.h),

                // Media Section
                MediaSectionWidget(
                  mediaList: controller.sessionData['media'] ?? [],
                  onViewMore: () {
                    // TODO: Navigate to media gallery view
                  },
                ),
                SizedBox(height: 20.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
