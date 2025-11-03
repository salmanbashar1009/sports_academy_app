import 'package:bikelog_strive_app/app/modules/invite_members/controllers/invite_members_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/utils.dart';

class InputFieldColumn extends StatelessWidget {
  InputFieldColumn({super.key});

  final InviteMembersController controller = Get.find<InviteMembersController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Obx(()=>Column(
        spacing: 24.h,
        children: [
          Utils.customTextFieldWithLabel(
              context: context,
              title: 'Email',
              hintText: 'Enter Email',
              radius: 4.r
          ),
          Utils.customDropdownContainer(context: context,
              title: 'Select Role',
              value: controller.selectedRole.value,
              items: controller.roles,
              onChanged: (value) {
                controller.selectedRole.value = value!;
              }),
          Utils.customDropdownContainer(context: context,
              title: 'Access',
              value: controller.selectedRole.value,
              items: controller.roles,
              onChanged: (value) {
                controller.selectedRole.value = value!;
              }),
          DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(

              border: Border(
                bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
              ),
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Utils.primaryButton(
                context: context,
                backgroundColor:AppColors.secondaryColor,
                radius: 16.r,
                title: 'Send Invite',
                fontSize: 16.sp,
                textColor: AppColors.primaryColor,
                onTap: (){
                  // Get.toNamed(Routes.profileDetails);
                }
            ),
          ),


        ],
      )),
    );
  }

}
