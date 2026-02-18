import 'package:bikelog_strive_app/app/modules/profile_parts/hand_over/views/hand_over_view.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/management_members/bindings/management_members_binding.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/management_members/views/management_members_view.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/my_children/bindings/my_children_binding.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/my_children/views/my_children_view.dart';

import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../controllers/profile_controller.dart';
import 'log_out_dialog_sheet.dart';

class InfoTileColumn extends StatelessWidget {
  const InfoTileColumn({super.key, required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final user = controller.userResponse.value;

      return Column(
        children: [
          // Sports - just display the sport name
          buildInfoTile(
            context: context,
            title: 'Sports',
            valueText: controller.storageSport.value.isNotEmpty
                ? controller.storageSport.value
                : user?.data?.sport,
          ),

          // Child section - only show for parents
          if (controller.storageRole.value.toLowerCase() == 'parent')
            buildInfoTile(
              context: context,
              title: 'Child',
              onTap: () {
                Get.to(
                  () => const MyChildrenView(),
                  binding: MyChildrenBinding(),
                );
              },
            ),

          buildInfoTile(
            context: context,
            title: 'Chat',
            onTap: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (context) => ChatModulesView()),
              // );
              Get.toNamed(Routes.CHAT_MODULES);
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Request',
            onTap: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (context) => RequestView()),
              // );
              Get.toNamed(Routes.PLAYER_REQUEST);
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Hand Over',
            onTap: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (context) => const HandOverView()),
              // );
              Get.to(() => HandOverView());
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Management Members',
            onTap: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (context) => const ManagementMembersView(),
              //   ),
              // );
              Get.to(
                () => const ManagementMembersView(),
                binding: ManagementMembersBinding(),
              );
            },
          ),
          if (user?.data?.role == 'admin')
            buildInfoTile(
              context: context,
              title: 'Subscription',
              valueText: user?.data?.isPremium == true ? 'Active' : 'Inactive',
            ),
          buildInfoTile(
            context: context,
            title: 'Terms Of Service',
            onTap: () {
              Get.toNamed(Routes.TERMS_OF_SERVICE);
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Privacy Policy',
            onTap: () {
              Get.toNamed(Routes.PRIVACY);
            },
          ),

          buildInfoTile(
            context: context,
            title: 'About us',
            onTap: () {
              Get.toNamed(Routes.ABOUT_US);
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Setting',
            onTap: () {
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(builder: (context) => SettingModulesView()),
              // );
              Get.toNamed(Routes.SETTING_MODULES);
            },
          ),

          // ✅ Logout Button
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => const LogOutDialogSheet(),
              );
            },
            child: Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(color: AppColors.greyColor),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.logout_outlined,
                    color: const Color(0xFFE62644),
                    size: 16.r,
                  ),
                  SizedBox(width: 16.w),
                  Text(
                    'Logout',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFE62644),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_outlined,
                    size: 14.r,
                    color: Colors.black.withAlpha(178),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget buildInfoTile({
    required BuildContext context,
    required String title,
    String? valueText,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.greyColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$title: ',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            valueText != null
                ? Text(
                    valueText,
                    softWrap: true,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w400,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : Icon(
                    Icons.arrow_forward_ios_outlined,
                    size: 14.r,
                    color: Colors.black.withAlpha(178),
                  ),
          ],
        ),
      ),
    );
  }
}
