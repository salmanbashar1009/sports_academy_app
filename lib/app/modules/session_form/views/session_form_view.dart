import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/button_row.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/common_input_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/custom_date_time_picker.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/file_picker_conteiner.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/gym_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/match_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/notes_and_attch_media_section.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/training_recovery_section.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/utils.dart';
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
                    : controller.selectedMember.value == 'Strength & Conditioning coach'
                    ? GymSection()
                    : TrainingRecoverySection(),

                NotesAndAttchMediaSection(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
