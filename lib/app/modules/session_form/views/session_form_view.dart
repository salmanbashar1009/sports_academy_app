import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/common_input_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/gym_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/location_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/match_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/notes_and_attch_media_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/training_recovery_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../controllers/session_form_controller.dart';

class SessionFormView extends StatelessWidget {
  SessionFormView({super.key});

  final controller = Get.put(SessionFormController());

  @override
  Widget build(BuildContext context) {
    debugPrint('\n\nSessionFormView build called\n');
    return Obx(
      () => Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 30.h),
                CommonInputSection(),
                controller.selectedSessionType.value == 'Match'
                    ? MatchSection()
                    : (controller.selectedSessionType.value == 'GYM' ||
                            controller.selectedMember.value ==
                                'Strength & Conditioning coach')
                        ? GymSection()
                        : TrainingRecoverySection(),
                LocationSection(),
                NotesAndAttchMediaSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
