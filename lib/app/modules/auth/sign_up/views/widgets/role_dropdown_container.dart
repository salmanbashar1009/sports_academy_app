import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class RoleDropDownContainer extends StatelessWidget {
  const RoleDropDownContainer({super.key, required this.controller});

  final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Utils.customDropdownContainer(
        context: context,
        title: "Role",
        value:controller.selectedRole.value ,
        items: controller.roles,
        onChanged: (value) {
          if(value != null){
            controller.selectedRole.value = value;
          }
        },
      ),
    );
  }
}
