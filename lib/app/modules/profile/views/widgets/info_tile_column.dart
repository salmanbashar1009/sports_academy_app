import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import 'log_out_dialog_sheet.dart';

class InfoTileColumn extends StatelessWidget {
  const InfoTileColumn({super.key});

  @override
  Widget build(BuildContext context) {
    return  Column(
      children: [
        buildInfoTile(
          context: context,
          title: 'Email',
          valueText: 'johnlee@example.com',
        ),
        buildInfoTile(
          context: context,
          title: 'Sport',
          valueText: 'Hurling',
        ),
        buildInfoTile(
          context: context,
          title: 'Approval',
        ),
        buildInfoTile(
          context: context,
          title: 'Subscription',
          valueText: 'Active',
        ),
        buildInfoTile(
          context: context,
          title: 'Change Password',
        ),
        buildInfoTile(
          context: context,
          title: 'Terms of Service',
        ),
        buildInfoTile(
          context: context,
          title: 'Privacey Policy',
        ),
        GestureDetector(
          onTap: (){
            showDialog(
              context: context,
              builder: (context) => LogOutDialogSheet(),
            );
          },
          child: Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: AppColors.greyColor,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.logout_outlined,
                  color: Color(0xFFE62644),
                  size: 16.r,
                ),
                SizedBox(width: 16.w),
                Text(
                  'Logout',
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE62644),
                  ),
                ),
                Spacer(),
                GestureDetector(
                  child: Icon(
                    Icons.arrow_forward_ios_outlined,
                    size: 14.r,
                    color: Colors.black.withAlpha(178),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
  Widget buildInfoTile({
    required BuildContext context,
    required String title,
    String? valueText,
    VoidCallback? onTap,
  }) {
    return Container(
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
            title,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          valueText != null
              ? Text(
            valueText,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w400),
          )
              : GestureDetector(
            child: Icon(
              Icons.arrow_forward_ios_outlined,
              size: 14.r,
              color: Colors.black.withAlpha(178),
            ),
          ),
        ],
      ),
    );
  }
}
