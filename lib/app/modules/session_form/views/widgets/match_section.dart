import 'package:bikelog_strive_app/app/modules/session_form/controllers/session_form_controller.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';

class MatchSection extends StatelessWidget {
   MatchSection({super.key});

  final controller = Get.find<SessionFormController>();


  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Utils.customTextFieldWithLabel(
            context: context,
            title: 'Opponent',
            hintText: 'Tiger',
            readOnly: true
        ),
        SizedBox(height: 20.h),
        Utils.customDropdownContainer(
          context: context,
          title: "Competition",
          value: controller.selectedCompetition.value,
          items: controller.competitions,
          width: 200.w,
          onChanged: (value) {},
        ),
      ],
    );
  }
}
