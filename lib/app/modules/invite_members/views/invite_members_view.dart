import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/invite_members/views/widgets/input_field_column.dart';
import 'package:bikelog_strive_app/app/modules/invite_members/views/widgets/tab_bar_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../../../core/constants/app_icons.dart';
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
          InputFieldColumn()
        ],
      ),
    );
  }
}
