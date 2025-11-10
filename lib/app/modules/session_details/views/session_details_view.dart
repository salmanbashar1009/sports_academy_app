import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/attendees_section.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/exercise_multi_select_container.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/gym_location_card.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/gym_session_info_card.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/media_section.dart';
import 'package:bikelog_strive_app/app/modules/session_details/views/widgets/session_details_button_row.dart';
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
          Utils.buildAppBarTitle(
            context: context,
            title: 'Session Details',
            subTitle: "Training/Recovery",
            icon: Icons.calendar_today_outlined,
          ),
          SizedBox(height: 16.h),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  spacing: 30.h,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Text(
                    //   '🤾‍♀️ Passing & Ball Control',
                    //   style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    //     fontWeight: FontWeight.w600,
                    //   ),
                    // ),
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
                          // TrainingRecoverySessionInfoCard(),
                          // MatchSessionInfoCard(),
                          GymSessionInfoCard(),
                          AttendeesSection(controller: controller),
                          GymLocationCard(),
                          ExerciseMultiSelectContainer(),
                          Utils.customTextFieldWithLabel(
                            context: context,
                            title: 'Notes/Instruction',
                            textColor: AppColors.textColor,
                            maxLine: 4,
                            hintText: 'No Attachments yet...',
                            radius: 6.r,
                          ),
                          MediaSection(),
                          SessionDetailsButtonRow(),
                          SizedBox(height: 1.h,)

                          // GymSessionInfoCard(),
                          // AttendeesSection(controller: controller),
                          // GymLocationCard(),
                          // ExerciseMultiSelectContainer(),
                          // Utils.customTextFieldWithLabel(
                          //   context: context,
                          //   title: 'Notes/Instruction',
                          //   textColor: AppColors.textColor,
                          //   maxLine: 4,
                          //   hintText: 'No Attachments yet...',
                          //   radius: 6.r
                          // ),
                          // MediaSection(),
                          // SessionDetailsButtonRow(),
                          // SizedBox(height: 1.h,)
                          // TrainingRecoverySessionInfoCard()
                          // MatchSessionInfoCard(),
                          // GymSessionInfoCard(),
                        ],
                      ),
                    ),
                    SizedBox(height: 32.h,)
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
