import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';

class MatchSection extends StatelessWidget {
   MatchSection({super.key});

  final controller = Get.find<SessionFormController>();
  final opponentController = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Utils.customTextFieldWithLabel(
          controller: opponentController,
          context: context,
          title: 'Opponent',
          hintText: 'Opponent'
          // readOnly: true
        ),
        SizedBox(height: 20.h),
        Utils.customDropdownContainer(
          context: context,
          title: "Competition",
          value: controller.selectedCompetition.value,
          items: controller.competitions,
          onChanged: (value) {
            controller.selectedCompetition.value = value!;
          },
        ),
      ],
    );
  }
}
