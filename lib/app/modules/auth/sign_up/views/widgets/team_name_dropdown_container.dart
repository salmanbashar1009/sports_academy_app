import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class TeamNameDropDownContainer extends StatelessWidget {
  const TeamNameDropDownContainer({super.key, required this.controller});

  final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Utils.customDropdownContainer(
        context: context,
        title: "Team Name",
        value: controller.selectedTeam.value,
        items: controller.teams,
        onChanged: (value) => controller.selectedTeam.value = value!,
      ),
    );
  }
}
