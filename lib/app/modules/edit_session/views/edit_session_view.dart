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

class EditSessionView extends GetView<EditSessionController> {
  const EditSessionView({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: "Edit Session",
            icon: Icons.edit_calendar_outlined,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Obx(
                () => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 30.h),
                      
                      // Common inputs (Session Type, Date & Time)
                      CommonInputSection(),
                      
                      // Conditional sections based on session type
                      controller.selectedSessionType.value == 'Match'
                          ? MatchSection()
                          : (controller.selectedSessionType.value == 'GYM' ||
                                  controller.selectedMember.value ==
                                      'Strength & Conditioning coach')
                              ? GymSection()
                              : TrainingRecoverySection(),
                      
                      // Location section
                      LocationSection(),
                      
                      // Notes and Attach Media section
                      NotesAndAttchMediaSection(),
                      
                      SizedBox(height: 20.h),

                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
