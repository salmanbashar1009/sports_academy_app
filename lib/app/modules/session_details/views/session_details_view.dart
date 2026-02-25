import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';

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
      backgroundColor: Colors.white,
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(color: AppColors.secondaryColor),
          );
        }

        if (controller.error.value != null &&
            controller.error.value!.isNotEmpty) {
          return _buildErrorState();
        }

        return SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 20.h),
                  child: Column(
                    children: [
                      SizedBox(height: 20.h),

                      // Session Info Section
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: SessionInfoSection(
                          sessionData: controller.sessionData,
                        ),
                      ),
                      SizedBox(height: 32.h),

                      // Players Attending Title
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Text(
                          'Players Attending',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w700,
                            color: AppColors.textColor,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),

                      // Attendees Section
                      AttendeesSectionWidget(
                        attendanceList: controller.attendanceList,
                        onViewAll: () {
                          Get.toNamed(
                            Routes.ATTENDEES_DETAILS,
                            arguments: controller.sessionData,
                          );
                        },
                      ),
                      SizedBox(height: 32.h),

                      // Notes Section
                      NotesInstructionsSection(
                        notes: controller.sessionData['note'] ?? '',
                      ),
                      SizedBox(height: 32.h),

                      // Media Section
                      MediaSectionWidget(
                        mediaList: controller.sessionData['media'] ?? [],
                        onViewMore: () {},
                      ),
                      SizedBox(height: 32.h),

                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Icon(Icons.arrow_back, size: 24.r, color: Colors.black87),
          ),
          SizedBox(width: 12.w),
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF2F7FA6), width: 2),
            ),
            child: Icon(
              Icons.calendar_today_outlined,
              size: 24.r,
              color: const Color(0xFF2F7FA6),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Session Details ',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2B4B62),
                  ),
                ),
                Text(
                  '(${controller.getSessionTypeLabel()})',
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2F7FA6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Column(
      children: [
        _buildAppBar(),
        Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(20.r),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60.r, color: Colors.red),
                  SizedBox(height: 16.h),
                  Text(
                    'Error Loading Session',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    controller.error.value ?? 'Unknown error',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
