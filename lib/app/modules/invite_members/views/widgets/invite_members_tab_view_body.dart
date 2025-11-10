import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/invite_members/controllers/invite_members_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';

class InviteMembersTabViewBody extends StatelessWidget {
  InviteMembersTabViewBody({super.key});

  final InviteMembersController controller =
      Get.find<InviteMembersController>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Obx(
        () => controller.tabBarSelectedIndex.value == 0
            ?
              /// Invite Admin body
              Column(
                spacing: 24.h,
                children: [
                  Utils.customTextFieldWithLabel(
                    context: context,
                    title: 'Email',
                    hintText: 'Enter Email',
                    radius: 4.r,
                  ),
                  Utils.customDropdownContainer(
                    context: context,
                    title: 'Select Role',
                    value: controller.selectedRole.value,
                    items: controller.roles,
                    radius: 4.r,
                    onChanged: (value) {
                      controller.selectedRole.value = value!;
                    },
                  ),
                  Utils.customDropdownContainer(
                    context: context,
                    title: 'Access',
                    value: controller.selectedRole.value,
                    items: controller.roles,
                    radius: 4.r,
                    onChanged: (value) {
                      controller.selectedRole.value = value!;
                    },
                  ),
                ],
              )
            :
              /// Invite Player body
              Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 24.r),
                    decoration: BoxDecoration(
                      border: Border.all(color: Color(0xFFD1D5DC)),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'ABCDEF123',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Color(0xFF1E546E),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Share this token with a player to join the team.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Color(0xFF0A0A0A),fontSize: 11.sp),
                        ),
                        SizedBox(height: 16.h),
                        Utils.primaryButton(
                          context: context,
                          title: 'Copy',
                          radius: 8.r,
                          width: 75.w,
                          backgroundColor: AppColors.secondaryColor,
                         fontSize: 16.sp,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h,),
                  Utils.customTextFieldWithLabel(context: context,hintText: 'Email',radius: 8.r,)
                ],
              ),
      ),
    );
  }
}
