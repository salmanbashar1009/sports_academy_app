import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../controllers/invite_members_controller.dart';

class TabBarContainer extends StatelessWidget {
   TabBarContainer({super.key});

  final InviteMembersController controller = Get.find<InviteMembersController>();


  @override
  Widget build(BuildContext context) {
    return  Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFF6C7278),
            width: 2.h,
          ),
        ),
      ),
      child: Obx(()=> Row(
        children: [
          Expanded(
            child: _buildTab(
              context: context,
              title: 'Invite Admin',
              isSelected: controller.tabBarSelectedIndex.value == 0,
              onTap: (){
                controller.onTabSelected(0);
              }
            ),
          ),

          Expanded(
            child: _buildTab(
              context: context,
              title: 'Invite Player',
              isSelected: controller.tabBarSelectedIndex.value == 1,
              onTap: (){
                controller.onTabSelected(1);
              }
            ),
          ),
        ],
      )),
    );
  }

  Widget _buildTab({
    required BuildContext context,
    required String title,
    required bool isSelected,
    VoidCallback? onTap,
  }) {
    return  GestureDetector(
      onTap: onTap,
      child: Container(
        padding:  EdgeInsets.symmetric(vertical: 8.r),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondaryColor.withAlpha(25) : Colors.transparent,
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
            color: isSelected ? Color(0xFF1E546E) : AppColors.greyColor,
          ),
        ),
      ),
    );
  }
}
