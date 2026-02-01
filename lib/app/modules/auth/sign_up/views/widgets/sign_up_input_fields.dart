import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/invite_token.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/name_and_email_input_fields.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/password_input_fields.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/role_dropdown_container.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/sport_dropdown_container.dart';
import 'package:bikelog_strive_app/app/modules/auth/sign_up/views/widgets/team_name_dropdown_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../controllers/sign_up_controller.dart';

class SignUpInputFields extends StatefulWidget {
  const SignUpInputFields({super.key, required this.controller});

  final SignUpController controller;

  @override
  State<SignUpInputFields> createState() => _SignUpInputFieldsState();
}

class _SignUpInputFieldsState extends State<SignUpInputFields> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final selectedRole = widget.controller.selectedRole.value;
      // final isAdmin = selectedRole == 'Admin/Coach';
      final isAdmin = selectedRole == 'Admin';
      final isManagementTeam = selectedRole == 'Management Team';
      final isPlayer = selectedRole == 'Player' || selectedRole == 'Parents';

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// role dropdown container
          RoleDropDownContainer(controller: widget.controller),
          SizedBox(height: 20.h),

          /// name and email input fields (common for all)
          NameAndEmailInputFields(controller: widget.controller),

          /// Admin specific fields
          if (isAdmin) ...[
            TeamNameInput(controller: widget.controller),
            SizedBox(height: 8.h),
            Text(
              "This selection configures the Team Name.",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.greyColor,
                fontSize: 11.sp,
              ),
            ),
            SizedBox(height: 20.h),
            SportDropDownContainer(controller: widget.controller),
            SizedBox(height: 8.h),
            Text(
              "This selection configures the pitch & lineup format.",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.greyColor,
                fontSize: 11.sp,
              ),
            ),
            SizedBox(height: 20.h),
            inviteToken(controller: widget.controller),
            SizedBox(height: 20.h),
          ],

          /// Coach/Management Team specific fields
          if (isManagementTeam) ...[
            inviteToken(controller: widget.controller),
            SizedBox(height: 20.h),
          ],

          /// Player specific fields
          if (isPlayer) ...[
            inviteToken(controller: widget.controller),
            SizedBox(height: 20.h),
          ],

          /// Password section (common for all)
          PasswordInputFields(controller: widget.controller),
        ],
      );
    });
  }
}
