import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../core/constants/app_images.dart';
import '../../../../../../core/utils/utils.dart';
import '../../../../../team/team_player_&_profile/modules/data/models/team_response_model.dart';


class PendingMemberTile extends StatelessWidget {
  const PendingMemberTile({
    super.key,
    required this.member,
    required this.onApprove,
    required this.onReject,
  });

  final PendingMember member;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 10.w, right: 10.w, bottom: 15.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF9F5), Color(0xFFFFE5D9).withOpacity(0.3)], // Adjusted alpha to opacity for safety
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // spacing: 5.h, // spacing parameter might not be available in all Flutter versions of Column, using SizedBox instead if needed or relying on mainAxisAlignment
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Utils.primaryButton(
              context: context,
              width: 85.w,
              height: 30.h,
              radius: 100.r,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFA8D5B0), Color(0xFFD4EDDA)],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: Color(0xFF0D542B),
                    size: 16.r,
                  ),
                   SizedBox(width: 4.w), // Added small spacing
                  Text(
                    'Approve',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Color(0xFF0D542B)),
                  ),
                ],
              ),
              onTap: onApprove,
            ),
          ),
          SizedBox(height: 5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 35.h,
                width: 35.h,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryColor, width: 2.w),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1), // Adjusted for compatibility
                      spreadRadius: 0.5,
                      blurRadius: 3,
                      offset: Offset(1, 2),
                    ),
                  ],
                  // Placeholder image since API doesn't provide one
                  image: DecorationImage(
                    image: AssetImage(AppImages.onboardingFourth),
                    fit: BoxFit.fill,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8.w,
                      children: [
                        Text(
                          "${member.firstName} ${member.lastName}".trim(),
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: Color(0xFF101828)),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFF2F7FA6).withOpacity(0.2), // Adjusted
                            borderRadius: BorderRadius.circular(99.r),
                          ),
                          child: Text(
                            member.role,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Color(0xFF1C4E66),
                                  fontSize: 10.sp,
                                ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      member.email,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Color(0xFF6A7282)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),
          Align(
            alignment: Alignment.centerRight,
            child: Utils.primaryButton(
              context: context,
              width: 85.w,
              height: 30.h,
              radius: 100.r,
              borderColor: Color(0xFFFFC9C9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cancel_outlined,
                    color: Color(0xFFE62644),
                    size: 16.r,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Reject',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Color(0xFFE62644)),
                  ),
                ],
              ),
              onTap: onReject,
            ),
          ),
        ],
      ),
    );
  }
}
