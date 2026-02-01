import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/toggle_button_custom.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../leader_board/modules/views/leader_board_modules_view.dart';

import '../controllers/team_modules_controller.dart';

class TeamModulesView extends GetView<TeamModulesController> {
  TeamModulesView({super.key});

  final RxBool isMonthView = true.obs;
  final RxString searchQuery = ''.obs;

  String _getInitials(String fullName) {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'P';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 65.h,
        elevation: 2,
        shadowColor: AppColors.strokeColor.withAlpha(150),
        title: Obx(
          () => ToggleButtonTeam(
            isMonthView: isMonthView.value,
            onChanged: (v) {
              isMonthView.value = v;
            },
          ),
        ),
        backgroundColor: AppColors.primaryColor,
        surfaceTintColor: Colors.transparent,
      ),

      body: Obx(() {
        return SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 12.h),

              /// -------------------- Search Bar --------------------
              if (!isMonthView.value)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: TextField(
                    onChanged: (value) {
                      searchQuery.value = value.toLowerCase();
                    },
                    decoration: InputDecoration(
                      hintText: 'Search players...',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14.sp,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.greyColor,
                        size: 20.sp,
                      ),
                      suffixIcon: searchQuery.value.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                searchQuery.value = '';
                              },
                              child: Icon(
                                Icons.close,
                                color: AppColors.greyColor,
                                size: 18.sp,
                              ),
                            )
                          : null,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 10.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: Color.fromARGB(113, 47, 126, 166),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: Color.fromARGB(113, 47, 126, 166),
                          width: 1.5,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: BorderSide(
                          color: Color.fromARGB(113, 47, 126, 166),
                        ),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),

              SizedBox(height: 12.h),

              /// If Month View → Show Leaderboard
              /// If Toggle Off → Show Team Roster
              if (isMonthView.value) ...[
                /// -------------------- Leaderboard Page --------------------
                LeaderBoardModulesView(),
              ] else ...[
                /// -------------------- Loading State --------------------
                if (controller.isLoading.value)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor,
                      ),
                    ),
                  )
                else if (controller.approvedMembers.isEmpty &&
                    controller.pendingMembers.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: Text(
                        'No team members',
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                  )
                else ...[
                  /// -------------------- Approved Members --------------------
                  if (controller.approvedMembers.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 8.h,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Approved Members (${controller.approvedMembers.length})',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      itemCount: controller.approvedMembers.length,
                      itemBuilder: (context, index) {
                        final filteredMembers = controller.approvedMembers
                            .where(
                              (member) =>
                                  member.fullName.toLowerCase().contains(
                                    searchQuery.value,
                                  ) ||
                                  member.email.toLowerCase().contains(
                                    searchQuery.value,
                                  ),
                            )
                            .toList();

                        if (index >= filteredMembers.length) {
                          return SizedBox.shrink();
                        }

                        final member = filteredMembers[index];
                        return _buildTeamMemberCardWithStats(
                          context,
                          member.fullName,
                          member.email,
                          member.role,
                          member.userId,
                        );
                      },
                    ),
                  ],

                  /// -------------------- Pending Members --------------------
                  if (controller.pendingMembers.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 16.h,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Pending Requests (${controller.pendingMembers.length})',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      itemCount: controller.pendingMembers.length,
                      itemBuilder: (context, index) {
                        final member = controller.pendingMembers[index];
                        return _buildPendingMemberCard(
                          context,
                          member.fullName,
                          member.email,
                        );
                      },
                    ),
                  ],
                ],
              ],

              SizedBox(height: 95.h),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildTeamMemberCardWithStats(
    BuildContext context,
    String fullName,
    String email,
    String role,
    String userId,
  ) {
    final theme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () {
        Get.toNamed('${Routes.PLAYER_PROFILE}?playerId=$userId');
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x332F7FA6), Color(0x0D2F7FA6)],
          ),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar with initials
                Container(
                  height: 50.h,
                  width: 50.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 2.w,
                    ),
                    color: AppColors.primaryColor.withOpacity(0.3),
                  ),
                  child: Center(
                    child: Text(
                      _getInitials(fullName),
                      style: theme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullName,
                        style: theme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 16.sp,
                          color: AppColors.textColor,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        email,
                        style: theme.bodySmall?.copyWith(
                          color: AppColors.greyColor,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    role.toUpperCase(),
                    style: theme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 11.sp,
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            // Stats row: Training, Matches, Gym
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatLabel(context, 'Training', 0),
                _buildStatLabel(context, 'Matches', 0),
                _buildStatLabel(context, 'Gym', 0),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatLabel(
    BuildContext context,
    String label,
    double percentage,
  ) {
    final theme = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          '${percentage.toStringAsFixed(0)}%',
          style: theme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14.sp,
            color: AppColors.textColor,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          label,
          style: theme.bodySmall?.copyWith(
            color: AppColors.greyColor,
            fontSize: 11.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildPendingMemberCard(
    BuildContext context,
    String fullName,
    String email,
  ) {
    final theme = Theme.of(context).textTheme;

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.amber[200] ?? Colors.orange),
        borderRadius: BorderRadius.circular(16.r),
        color: Colors.amber[50],
      ),
      child: Row(
        children: [
          // Avatar with initials
          Container(
            height: 50.h,
            width: 50.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.orange, width: 2.w),
              color: Colors.orange.withOpacity(0.2),
            ),
            child: Center(
              child: Text(
                _getInitials(fullName),
                style: theme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                  color: Colors.orange,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fullName,
                  style: theme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.sp,
                    color: AppColors.textColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  email,
                  style: theme.bodySmall?.copyWith(
                    color: AppColors.greyColor,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              'PENDING',
              style: theme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11.sp,
                color: Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
