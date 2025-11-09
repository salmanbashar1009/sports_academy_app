import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/invite_members/views/widgets/invite_members_tab_view_body.dart';
import 'package:bikelog_strive_app/app/modules/invite_members/views/widgets/tab_bar_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../routes/app_pages.dart';
import '../../profile_parts/assign_capabilities/views/bottom_sheet.dart';
import '../controllers/invite_members_controller.dart';

class InviteMembersView extends GetView<InviteMembersController> {
  const InviteMembersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Utils.buildAppBarTitle(
            context: context,
            title: 'Invite Members',
            elevation: 0,
            child: Image.asset(AppIcons.profileHeaderIcon, width: 22.w),
          ),
          SizedBox(height: 30.h,),
          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 20.w),
            child: TabBarContainer(),
          ),
          SizedBox(height: 30.h,),
          InviteMembersTabViewBody(),
          SizedBox(height: 24.h,),
          Padding(
            padding:  EdgeInsets.symmetric(horizontal: 24.w
            ),
            child: DecoratedBox(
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
                    showPermissionsBottomSheet(context);
                    //Get.to(AssignCapabilitiesView());
                  }
              ),
            ),
          ),
        ],
      ),
    );
  }
}
