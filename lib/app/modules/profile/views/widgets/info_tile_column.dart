import 'package:bikelog_strive_app/app/modules/profile_parts/player_request/views/player_request_view.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/hand_over/views/hand_over_view.dart';
import 'package:bikelog_strive_app/app/modules/profile_parts/management_members/views/management_members_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../profile_parts/about_us/views/about_us_view.dart';
import '../../../profile_parts/chat/modules/views/chat_modules_view.dart';
import '../../../profile_parts/privacy/views/privacy_view.dart';
import '../../../profile_parts/terms_of_service/views/terms_of_service_view.dart';
import '../../../setting/modules/views/setting_modules_view.dart';
import '../../controllers/profile_controller.dart';
import 'log_out_dialog_sheet.dart';

class InfoTileColumn extends StatelessWidget {
  const InfoTileColumn({super.key, required this.controller});

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    // final isPlayer = controller.userResponse.value?.data?.role == 'player';
    return Obx(() {
      final user = controller.userResponse.value;
      // Get email from storage first, then fallback to API, no hardcoded data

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

          // controller.navigateToSportsPage(sport);
          //  Approval navigates to PlayerRequestView()
          buildInfoTile(
            context: context,
            title: 'Chat',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ChatModulesView()),
              );
            },
          ),
          // buildInfoTile(
          //   context: context,
          //   title: 'Attendance',
          //   onTap: () {
          //     Get.to(
          //       () => AttendeesDetailsView(),
          //       binding: AttendeesDetailsBinding(),
          //     );
          //   },
          // ),
          buildInfoTile(
            context: context,
            title: 'Request',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RequestView()),
              );
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Hand Over',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HandOverView()),
              );
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Management Members',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ManagementMembersView(),
                ),
              );
            },
          ),
          if (user?.data?.role == 'admin')
            buildInfoTile(
              context: context,
              title: 'Subscription',
              valueText: user?.data?.isPremium == true ? 'Active' : 'Inactive',
            ),
          // buildInfoTile(context: context, title: 'Change Password'),
          buildInfoTile(
            context: context,
            title: 'Terms Of Service',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TermsOfServiceView()),
              );
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Privacy Policy',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => PrivacyView()),
              );
            },
          ),

          buildInfoTile(
            context: context,
            title: 'About us',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AboutUsView()),
              );
            },
          ),
          buildInfoTile(
            context: context,
            title: 'Setting',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingModulesView()),
              );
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

  // ✅ FIXED: Whole tile is now clickable
  Widget buildInfoTile({
    required BuildContext context,
    required String title,
    String? valueText,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque, // ensures full tile tap detection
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
