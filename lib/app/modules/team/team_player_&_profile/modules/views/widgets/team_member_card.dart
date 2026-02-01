import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../../core/constants/app_colors.dart';
import '../../../../../../core/utils/utils.dart';
import '../../data/models/team_response_model.dart';
import 'simple_gradient_progress_bar.dart';

class TeamMemberCard extends StatelessWidget {
  const TeamMemberCard({super.key, required this.member, required this.onTap});

  final TeamMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 10.w, right: 10.w, bottom: 15.h),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2F7FA6).withOpacity(0.05),
            Color(0xFF2F7FA6).withOpacity(0.2),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40.h,
                width: 40.h,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.primaryColor, width: 2.w),
                  shape: BoxShape.circle,
                  color: Colors.grey.shade200,
                ),
                child: Icon(
                  Icons.person,
                  size: 20.sp,
                  color: Colors.grey.shade400,
                ),
              ),
              SizedBox(width: 16.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.fullName,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    member.role.toUpperCase(),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Color(0xFF6A7282)),
                  ),
                ],
              ),
              Spacer(),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            height: 1.h,
            width: double.infinity,
            color: Color(0xFFF3F4F6),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Text(
                'Status',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Color(0xFF4A5565)),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: member.status == 'approved'
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(4.r),
                ),
                child: Text(
                  member.status.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: member.status == 'approved'
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          SizedBox(
            width: double.infinity,
            child: Utils.primaryButton(
              context: context,
              backgroundColor: AppColors.secondaryColor,
              radius: 16.r,
              title: 'View Profile',
              fontSize: 16.sp,
              textColor: AppColors.primaryColor,
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }
}
