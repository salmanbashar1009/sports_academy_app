import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/invite_members/views/widgets/invite_members_tab_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../controllers/invite_members_controller.dart';

class InviteMembersView extends GetView<InviteMembersController> {
  const InviteMembersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(kToolbarHeight),
        child: Utils.buildAppBarTitle(
          context: context,
          title: 'Invite Members',
          elevation: 0,
          child: Image.asset(AppIcons.profileHeaderIcon, width: 22.w),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              SizedBox(height: 30.h),
              InviteMembersTabViewBody(),
              SizedBox(height: 24.h),
              Obx(
                () => DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Color(0xFF1C4E66), width: 2.r),
                    ),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Utils.primaryButton(
                    context: context,
                    backgroundColor: AppColors.secondaryColor,
                    radius: 16.r,
                    title: 'Send Invite',
                    fontSize: 16.sp,
                    textColor: AppColors.primaryColor,
                    isLoading: controller.isLoading,
                    onTap: controller.isLoading.value
                        ? null
                        : () async {
                            // Get email and role from the form
                            final email = controller.emailController.value.text
                                .trim();
                            final role = controller.selectedRole.value;

                            if (email.isEmpty) {
                              Get.snackbar(
                                'Error',
                                'Please enter an email address',
                              );
                              return;
                            }

                            // Call API to send invite
                            final success = await controller.sendInvite(
                              email: email,
                              role: role,
                            );

                            if (success) {
                              // Show success dialog
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16.r),
                                    ),
                                    backgroundColor: Colors.white,
                                    title: Text(
                                      'Invitation Sent',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1E546E),
                                          ),
                                    ),
                                    content: Text(
                                      'The invitation has been sent successfully to $email.',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    ),
                                    actions: [
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                            controller.emailController.value
                                                .clear();
                                            controller.selectedRole.value =
                                                'Management Members';
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.secondaryColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.r),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              vertical: 12.h,
                                            ),
                                          ),
                                          child: Text(
                                            'OK',
                                            style: TextStyle(
                                              color: AppColors.primaryColor,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                            } else {
                              // Note: actual error message is shown via controller snackbar
                            }
                          },
                  ),
                ),
              ),
              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }
}




//showPermissionsBottomSheet(context); // <- important to implement