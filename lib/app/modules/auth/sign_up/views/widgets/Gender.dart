import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class GenderSelect extends StatelessWidget {
  const GenderSelect({super.key, required this.controller});

  final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
          () => Utils.customDropdownContainer(
        context: context,
        title: "Gender",
        value: controller.selectGender.value,
        items: controller.gender,
        onChanged: (value) => controller.selectGender.value = value!,
      ),
    );
  }
}
