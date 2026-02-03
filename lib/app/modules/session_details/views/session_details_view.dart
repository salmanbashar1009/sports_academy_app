import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';

import '../controllers/session_details_controller.dart';
import 'widgets/attendees_section.dart';
import 'widgets/media_section.dart';
import 'widgets/notes_instructions_section.dart';
import 'widgets/repeat_dates_section.dart';
import 'widgets/session_info_section.dart';

class SessionDetailsView extends GetView<SessionDetailsController> {
  const SessionDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.primaryColor),
          );
        }

        // Show error message if there's an error
        if (controller.error.value != null &&
            controller.error.value!.isNotEmpty) {
          return SingleChildScrollView(
            child: Column(
              children: [
                // App Bar
                Utils.buildAppBarTitle(
                  context: context,
                  title: 'Error',
                  textColor: AppColors.secondaryColor,
                  backgroundColor: AppColors.primaryColor,
                  elevation: 0,
                ),
                SizedBox(height: 20.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Error Loading Session',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          controller.error.value ?? '',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: SessionInfoSection(sessionData: controller.sessionData),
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

              // Training Details Section (only for training sessions)
              if (controller.isTrainingSession())
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 16.w),
                  padding: EdgeInsets.all(12.h),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Traning Details',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Intensity',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  controller.sessionData['intensity'] != null
                                      ? controller.sessionData['intensity']
                                            .toString()
                                            .replaceFirst(
                                              controller
                                                  .sessionData['intensity']
                                                  .toString()[0],
                                              controller
                                                  .sessionData['intensity']
                                                  .toString()[0]
                                                  .toUpperCase(),
                                            )
                                      : '-',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Duration',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '${controller.sessionData['durationInMinutes'] ?? 0} min',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (controller.isTrainingSession()) SizedBox(height: 20.h),

              // Repeat Dates Section (if any)
              RepeatDatesSection(
                repeatDates: controller.sessionData['repeatDates'] ?? [],
              ),
              if ((controller.sessionData['repeatDates'] as List?)
                      ?.isNotEmpty ??
                  false)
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
      }),
    );
  }
}
