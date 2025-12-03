
import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class TeamNameDropDownContainer extends StatelessWidget {
  const TeamNameDropDownContainer({super.key, required this.controller});

  final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Team Name',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
           icon: Icons.people_alt,
          hintText: 'Enter Team Name',
          controller: controller.teamNameController,
        ),
      ],
    );
  }
}
