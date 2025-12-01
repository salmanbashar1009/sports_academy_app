
import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/utils.dart';
import '../../controllers/sign_up_controller.dart';

class inviteLink extends StatelessWidget {
  const inviteLink({super.key, required this.controller});

  final SignUpController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Invite code / link (optional)',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: AppColors.greyColor),
        ),
        Utils.customTextField(
          context: context,
          icon: Icons.link,
          hintText: 'Enter ...',
          controller: controller.invitelinkController,
        ),
      ],
    );
  }
}
