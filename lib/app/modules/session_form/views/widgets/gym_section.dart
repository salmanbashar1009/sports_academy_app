import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/player_selection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';
import 'exercises_selection_container.dart';

class GymSection extends StatelessWidget {
   GymSection({super.key});

   final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 20.h,  // Using spacing property for cleaner code if supported, else SizedBox
      children: [
        Utils.customTextFieldWithLabel(
          context: context,
          title: 'Duration (minutes)',
          hintText: 'Enter Duration in minute',
          suffixIcon: Icon(Icons.access_time_outlined,color: AppColors.greyColor,size: 16.r,),
        ),
        // Utils.customTextFieldWithLabel(
        //   context: context,
        //   title: 'Tag Player (Tag someone with you)',
        //   hintText: 'Enter ...',
        // ),
        PlayerSelectionContainer(),
        ExercisesSelectionContainer(),

      ],);
  }
}
