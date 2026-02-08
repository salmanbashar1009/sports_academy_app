import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/modules/team/team_player_&_profile/modules/views/widgets/toggle_button_custom.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../leader_board/modules/views/leader_board_modules_view.dart';
import '../controllers/team_modules_controller.dart';

/// NOTE: This view is displayed in the "Leaderboard" tab (due to swapped content)
/// - "Team" toggle shows Team Roster WITH stats (Training, Matches, Gym)
/// - "Leaderboard" toggle shows simple players WITHOUT stats
/// The "Team" tab shows LeaderBoardModulesView which displays simple player cards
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

  Color _getRankColor(int rank) {
    if (rank == 1) return const Color(0xFFFFD700); // Gold
    if (rank == 2) return const Color(0xFFC0C0C0); // Silver
    if (rank == 3) return const Color(0xFFCD7F32); // Bronze
    return const Color(0xFF2F7FA6); // Default blue
  }

  /// Calculate percentage from attended and total
  double _calculatePercentage(int attended, int total) {
    if (total == 0) return 0;
    return (attended / total) * 100;
  }

  @override
  Widget build(BuildContext context) {
    // If embedded in another page (no appBar context), use just the body content
    if (ModalRoute.of(context)?.isFirst != true) {
      return _buildContent();
    }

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
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    return Obx(() {
      return SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 12.h),

            /// If isMonthView = true → Show Team Roster
            /// If isMonthView = false → Show Leaderboard
            if (isMonthView.value) ...[
              /// -------------------- Team Roster Page --------------------
              /// -------------------- Search Bar --------------------
              Padding(
                padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 12.h),
                child: TextField(
                  onChanged: (value) {
                    searchQuery.value = value.toLowerCase();
                  },
                  decoration: InputDecoration(
                    hintText: 'Search team members...',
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
                        rank: index + 1,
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
            ] else ...[
              /// -------------------- Leaderboard Page --------------------
              LeaderBoardModulesView(),
            ],

            SizedBox(height: 95.h),
          ],
        ),
      );
    });
  }

  Widget _buildTeamMemberCardWithStats(
    BuildContext context,
    String fullName,
    String email,
    String role,
    String userId, {
    int rank = 0,
  }) {
    final theme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: () {
        Get.toNamed('${Routes.PLAYER_PROFILE}?playerId=$userId');
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Rank Badge
                if (rank > 0)
                  rank <= 3
                      ? SizedBox(
                          height: 40.h,
                          width: 40.h,
                          child: Image.asset(
                            'assets/analytics/rank_$rank.png',
                            fit: BoxFit.contain,
                          ),
                        )
                      : Container(
                          height: 32.h,
                          width: 32.h,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getRankColor(rank),
                          ),
                          child: Center(
                            child: Text(
                              '#$rank',
                              style: theme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontSize: 14.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                SizedBox(width: 8.w),
                // Avatar with initials
                Container(
                  height: 31.h,
                  width: 31.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF2F7FA6),
                  ),
                  child: Center(
                    child: Text(
                      _getInitials(fullName),
                      style: theme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16.sp,
                        color: Colors.white,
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
                          fontWeight: FontWeight.w700,
                          fontSize: 16.sp,
                          color: const Color(0xFF10284A),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        email,
                        style: theme.bodySmall?.copyWith(
                          color: AppColors.greyColor,
                          fontSize: 12.sp,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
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
            SizedBox(height: 16.h),
            // Stats row: Training, Matches, Gym using Chips
            // Get attendance stats from API data
            Obx(() {
              final attendance = controller.getAttendanceForPlayer(userId);
              final trainingPercent = attendance != null
                  ? _calculatePercentage(
                      attendance.sessionStats.attended,
                      attendance.sessionStats.total,
                    )
                  : 0.0;
              final matchesPercent = attendance != null
                  ? _calculatePercentage(
                      attendance.matchStats.attended,
                      attendance.matchStats.total,
                    )
                  : 0.0;
              final gymPercent = attendance?.overall.attendanceRate ?? 0.0;

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatChip(context, 'Training', trainingPercent),
                  SizedBox(width: 8.w),
                  _buildStatChip(context, 'Matches', matchesPercent),
                  SizedBox(width: 8.w),
                  _buildStatChip(context, 'Gym', gymPercent),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(BuildContext context, String label, double percentage) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBE6), // Light yellow background
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFF5EDC0)),
        ),
        child: Center(
          child: Text(
            '$label ${percentage.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF10284A),
            ),
          ),
        ),
      ),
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
