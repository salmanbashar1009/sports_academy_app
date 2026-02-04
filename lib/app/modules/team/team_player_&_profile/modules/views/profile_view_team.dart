import 'package:bikelog_strive_app/app/core/constants/app_icons.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/profile/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_images.dart';
import '../../../../profile/views/widgets/profile_avatar.dart';
import '../../../match_log/modules/views/match_log_modules_view.dart';
import '../../../personal_season/modules/views/personal_season_modules_view.dart';
import '../../../trainig_log/modules/views/trainig_log_modules_view.dart';
import 'add_injury_modal_sheet.dart';
import 'add_result_mopdal_sheet.dart';
import 'fitness_test_history.dart';
import '../controllers/profile_view_team_controller.dart';

class ProfileViewTeam extends GetView<ProfileViewTeamController> {
  ProfileViewTeam({super.key});

  @override
  final ProfileViewTeamController controller = Get.put(
    ProfileViewTeamController(),
  );

  final profileController = Get.find<ProfileController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Utils.buildAppBarTitle(
              context: context,
              title: 'Profile',
              textColor: AppColors.primaryColor,
              backgroundColor: AppColors.secondaryColor,
              iconPath: AppIcons.profileHeaderIcon,
              elevation: 0,
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Header image
                    Container(
                      width: double.infinity,
                      height: 160.h,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryColor,
                        image: DecorationImage(
                          image: AssetImage(AppImages.bgCircle),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
        
                    // Profile Card
                    Transform.translate(
                      offset: Offset(0, -55.h),
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 20.w),
                        child: Card(
                          elevation: 12,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          shadowColor: const Color(0xFF000000).withAlpha(50),
                          color: AppColors.primaryColor,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            child: Column(
                              children: [
                                Transform.translate(
                                  offset: Offset(0, -50.h),
                                  child: Obx(() {
                                    final user =
                                        profileController.currentUser.value;
                                    return Column(
                                      children: [
                                        ProfileAvatar(imageUrl: user?.imageUrl),
                                        SizedBox(height: 8),
                                        Text(
                                          user?.role.capitalizeFirst ?? 'User',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${user?.firstName ?? ''} ${user?.lastName ?? ''}'
                                                  .trim()
                                                  .isEmpty
                                              ? 'No name'
                                              : '${user?.firstName ?? ''} ${user?.lastName ?? ''.trim()}',
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                      ],
                                    );
                                  }),
                                ),
                                Transform.translate(
                                  offset: Offset(0, -16.h),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildStatCard(
                                        context,
                                        '92%',
                                        'Training\nAttendance',
                                        'View',
                                        0,
                                      ),
                                      _buildStatCard(
                                        context,
                                        '88%',
                                        'Match\nAttendance',
                                        'View',
                                        1,
                                      ),
                                      _buildStatCard(
                                        context,
                                        '12',
                                        'Personal\nSessions',
                                        'View',
                                        2,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
        
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        children: [
                          // Fitness Test Section
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Fitness Test Results',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          PlayerFitnessOverview(),
                                    ),
                                  );
                                },
                                child: Text(
                                  'View all',
                                  style: TextStyle(
                                    color: AppColors.secondaryColor,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
        
                          // Fitness Test Table
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Column(
                              children: [
                                // Header Row
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 14.h,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Text(
                                          'Discipline',
                                          textAlign: TextAlign.left,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondaryColor,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Test1',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondaryColor,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Test2',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondaryColor,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Best',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondaryColor,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Change',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.secondaryColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(height: 1, color: Colors.grey.shade300),
                                _buildFitnessRow(
                                  context,
                                  'Sprint 40m',
                                  '5.12 s',
                                  '5.05 s',
                                  '5.05 s',
                                  '-1.8%',
                                  isNegative: true,
                                ),
                                Divider(height: 1, color: Colors.grey.shade300),
                                _buildFitnessRow(
                                  context,
                                  'Beep test',
                                  '12.4',
                                  '13.1',
                                  '13.5',
                                  '+8.8%',
                                  isNegative: false,
                                ),
                                Divider(height: 1, color: Colors.grey.shade300),
                                _buildFitnessRow(
                                  context,
                                  'Endurance',
                                  '52 ml/kg',
                                  '54 ml/kg',
                                  '55 ml/kg',
                                  '+5.7%',
                                  isNegative: false,
                                ),
                              ],
                            ),
                          ),
        
                          SizedBox(height: 16.h),
        
                          // Add Fitness Test Button
                          SizedBox(
                            width: double.infinity,
                            child: Utils.primaryButton(
                              context: context,
                              backgroundColor: AppColors.secondaryColor,
                              radius: 16.r,
                              title: '+ Add Fitness Test',
                              fontSize: 16.sp,
                              textColor: AppColors.primaryColor,
                              onTap: () {
                                controller.addFitnessTest();
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => AddResultView(),
                                );
                              },
                            ),
                          ),
        
                          SizedBox(height: 32.h),
        
                          // Injuries Section
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Injuries',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Obx(() {
                            final user = profileController.currentUser.value;
                            if (user?.injuries != null &&
                                user?.injuries.isNotEmpty == true) {
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: user?.injuries.length ?? 0,
                                itemBuilder: (context, index) {
                                  final injury = user?.injuries[index];
                                  return Container(
                                    margin: EdgeInsets.only(bottom: 8.h),
                                    padding: EdgeInsets.all(12.w),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.red.shade300,
                                      ),
                                      borderRadius: BorderRadius.circular(8.r),
                                      color: Colors.red.shade50,
                                    ),
                                    child: Text(
                                      injury.toString(),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: Colors.red.shade900,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                },
                              );
                            } else {
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'No injuries recorded',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              );
                            }
                          }),
        
                          SizedBox(height: 24.h),
        
                          // Sport Section
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Sport',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Obx(() {
                            final user = profileController.currentUser.value;
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                user?.sport ?? 'Not specified',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            );
                          }),
        
                          SizedBox(height: 24.h),
        
                          // Premium Status
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Premium Status',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Obx(() {
                            final user = profileController.currentUser.value;
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: (user?.isPremium ?? false)
                                    ? Colors.amber.shade100
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                (user?.isPremium ?? false)
                                    ? '⭐ Premium'
                                    : 'Free Account',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: (user?.isPremium ?? false)
                                      ? Colors.amber.shade900
                                      : Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          }),
        
                          SizedBox(height: 24.h),
        
                          // Teams Created Section
                          Obx(() {
                            final user = profileController.currentUser.value;
                            if (user?.myCreatedTeams != null &&
                                user?.myCreatedTeams.isNotEmpty == true) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Teams Created',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: user?.myCreatedTeams.length ?? 0,
                                    itemBuilder: (context, index) {
                                      final team = user?.myCreatedTeams[index];
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 8.h),
                                        padding: EdgeInsets.all(12.w),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColors.secondaryColor,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.groups_outlined,
                                              color: AppColors.secondaryColor,
                                              size: 18.r,
                                            ),
                                            SizedBox(width: 8.w),
                                            Expanded(
                                              child: Text(
                                                team.toString(),
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  color: Colors.black87,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24.h),
                                ],
                              );
                            }
                            return SizedBox.shrink();
                          }),
        
                          // Parent Of Section
                          Obx(() {
                            final user = profileController.currentUser.value;
                            if (user?.parentOf != null &&
                                user?.parentOf.isNotEmpty == true) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'Parent Of',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  SizedBox(height: 12.h),
                                  ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: user?.parentOf.length ?? 0,
                                    itemBuilder: (context, index) {
                                      final child = user?.parentOf[index];
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 8.h),
                                        padding: EdgeInsets.all(12.w),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.blue.shade300,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            8.r,
                                          ),
                                          color: Colors.blue.shade50,
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.person_outline,
                                              color: Colors.blue.shade700,
                                              size: 18.r,
                                            ),
                                            SizedBox(width: 8.w),
                                            Expanded(
                                              child: Text(
                                                child.toString(),
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  color: Colors.blue.shade900,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                  SizedBox(height: 24.h),
                                ],
                              );
                            }
                            return SizedBox.shrink();
                          }),
        
                          SizedBox(height: 24.h),
        
                          // Add Injury Button
                          SizedBox(
                            width: double.infinity,
                            child: Utils.primaryButton(
                              context: context,
                              backgroundColor: AppColors.secondaryColor,
                              radius: 16.r,
                              title: '+ Add Injury',
                              fontSize: 16.sp,
                              textColor: AppColors.primaryColor,
                              onTap: () {
                                controller.addInjury();
                                showCustomModalTeamsInjury(context);
                              },
                            ),
                          ),
        
                          SizedBox(height: 32.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Stat Card - navigate to TrainigLogModulesView
  Widget _buildStatCard(
    BuildContext context,
    String value,
    String label,
    String action,
    int index,
  ) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w),
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 24.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.sp, color: Colors.grey.shade600),
            ),
            SizedBox(height: 8.h),
            TextButton(
              onPressed: () {
                if (index == 0) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TrainigLogModulesView()),
                  );
                } else if (index == 1) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => MatchLogModulesView()),
                  );
                } else if (index == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PersonalSeasonModulesView(),
                    ),
                  );
                }
              },
              child: Text(
                action,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fitness Row
  Widget _buildFitnessRow(
    BuildContext context,
    String discipline,
    String test1,
    String test2,
    String best,
    String change, {
    required bool isNegative,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              discipline,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.secondaryColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              test1,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Text(
              test2,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Text(
              best,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.sp, color: Colors.grey.shade700),
            ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    change,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: isNegative ? Colors.red : Colors.green,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: 2.w),
                Icon(
                  Icons.chevron_right,
                  size: 18.sp,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
