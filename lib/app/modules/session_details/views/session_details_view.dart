import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/gym_session_info_card.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/match_session_info_card.dart';

import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/training_recovery_session_info_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/utils/utils.dart';
import '../controllers/session_details_controller.dart';

class SessionDetailsView extends GetView<SessionDetailsController> {
  const SessionDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Obx(
            () => Utils.buildAppBarTitle(
              context: context,
              title: 'Session Details',
              subTitle: controller.sessionType.value.isEmpty
                  ? "Session"
                  : controller.sessionType.value,
              icon: Icons.calendar_today_outlined,
            ),
          ),
          SizedBox(height: 16.h),
          Expanded(
            child: Obx(() {
              // Show loading indicator
              if (controller.isLoading.value) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.secondaryColor,
                  ),
                );
              }

              return SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    spacing: 30.h,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.strokeColor),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 30.h,
                          children: [
                            // Show the appropriate card based on session type
                            // Check if coming from player view
                            if (controller.sessionType.value == 'Match')
                              MatchSessionInfoCard(
                                isPlayerView: controller.isPlayerView.value,
                              )
                            else if (controller.sessionType.value == 'GYM')
                              GymSessionInfoCard(
                                isPlayerView: controller.isPlayerView.value,
                              )
                            else if (controller.sessionType.value ==
                                    'Recovery' ||
                                controller.sessionType.value == 'Training')
                              TrainingRecoverySessionInfoCard(
                                isPlayerView: controller.isPlayerView.value,
                              )
                            else
                              // Fallback for unknown types
                              Center(
                                child: Text(
                                  'Session type not supported',
                                  style: TextStyle(color: AppColors.greyColor),
                                ),
                              ),
                            SizedBox(height: 1.h),
                          ],
                        ),
                      ),
                      SizedBox(height: 32.h),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
