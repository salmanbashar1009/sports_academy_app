import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../core/utils/utils.dart';
import '../controllers/edit_session_controller.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/common_input_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/gym_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/location_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/match_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/notes_and_attch_media_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/training_recovery_section.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditSessionView extends StatelessWidget {
  const EditSessionView({super.key});
  
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EditSessionController>();

    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: "Edit Session",
            icon: Icons.edit_calendar_outlined,
          ),
          Expanded(
            child: Obx(() {
              // Show loading indicator while fetching data
              if (controller.isLoadingData.value) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.secondaryColor,
                  ),
                );
              }

              return SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 30.h),

                      // Common inputs (Session Type disabled, Date & Time)
                      CommonInputSection(isEditing: true),

                      // Conditional sections based on session type
                      if (controller.sessionType == 'Match')
                        MatchSection()
                      else if (controller.sessionType == 'GYM')
                        GymSection()
                      else if (controller.sessionType == 'Training' ||
                          controller.sessionType == 'Recovery')
                        TrainingRecoverySection(),

                      // Location
                      LocationSection(),

                      // Notes and Media
                      NotesAndAttchMediaSection(),

                      SizedBox(height: 20.h),

                      // Cancel session checkbox
                      Row(
                        children: [
                          Obx(() => Checkbox(
                                value: controller.cancelSession.value,
                                onChanged: (value) {
                                  controller.cancelSession.value = value ?? false;
                                },
                              )),
                          Text(
                            'Cancel this session',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),

                      SizedBox(height: 30.h),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: Utils.primaryButton(
                              context: context,
                              title: 'Cancel',
                              backgroundColor: Colors.red.shade100,
                              textColor: Colors.red,
                              borderColor: Colors.red,
                              onTap: controller.cancelEditing,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Utils.primaryButton(
                              context: context,
                              title: 'Save Changes',
                              backgroundColor: AppColors.secondaryColor,
                              textColor: Colors.white,
                              onTap: controller.saveChanges,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 40.h),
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
