import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class SportDropDownContainer extends StatelessWidget {
  const SportDropDownContainer({super.key, required this.controller});

 final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Utils.customDropdownContainer(
        context: context,
        title: "Sport (Admin only)",
        popupWidth: MediaQuery.of(context).size.width * 0.7,
        value:controller.selectedSport.value,
        items: controller.sports,
        onChanged: (value) => controller.selectedSport.value = value!,
      ),
    );
  }
}
