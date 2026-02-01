import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:bikelog_strive_app/app/modules/session_form/views/widgets/player_selection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/utils/utils.dart';

class MatchSection extends StatelessWidget {
  MatchSection({super.key});

  final controller = Get.find<SessionFormController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 20.h,
      children: [
        Utils.customTextFieldWithLabel(
          controller: controller.opponentTeamController,
          context: context,
          title: 'Opponent',
          hintText: 'Enter opponent team name',
        ),
        SizedBox(height: 4.h),
        Obx(() {
          if (controller.opponentError.value.isNotEmpty) {
            return Text(
              controller.opponentError.value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.red,
                fontSize: 12.sp,
              ),
            );
          }
          return SizedBox.shrink();
        }),
        SizedBox(height: 12.h),
        Obx(
          () => Utils.customDropdownContainer(
            context: context,
            title: "Competition",
            value: controller.selectedCompetition.value,
            items: controller.competitions,
            onChanged: (value) {
              controller.selectedCompetition.value = value!;
            },
          ),
        ),
        PlayerSelectionContainer(),
      ],
    );
  }
}
