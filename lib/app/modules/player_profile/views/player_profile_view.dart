import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/player_profile_controller.dart';
import 'widgets/fitness_test_results_section.dart';
import 'widgets/injuries_section.dart';
import 'widgets/parent_of_section.dart';
import 'widgets/profile_card.dart';
import 'widgets/profile_header.dart';
import 'widgets/teams_created_section.dart';
import 'dialogs/add_fitness_test_dialog.dart';
import 'dialogs/add_injury_dialog.dart';

class PlayerProfileView extends GetView<PlayerProfileController> {
  const PlayerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final playerId =
        Get.parameters['playerId'] ??
        Get.find<PlayerProfileController>().playerId;

    debugPrint('📋 PlayerProfileView - playerId: "$playerId"');

    Future.microtask(() => controller.fetchUserProfile(playerId));

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return _buildErrorState(context);
        }

        final profile = controller.userProfile.value;

        if (profile == null) {
          return const Center(child: Text('No profile data available'));
        }

        return Column(
          children: [
            const ProfileHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHeaderImage(),
                    Obx(
                      () => ProfileCard(
                        profile: profile,
                        // ⚠️ ISSUE: controller.playerAnalytics.value is NULL
                        // This is showing N/A for Training Attendance, Match Attendance, Personal Sessions
                        //
                        // FIX NEEDED: The fetchPlayerAnalytics() method in PlayerProfileController needs to:
                        // 1. Get teamId from FlutterSecureStorage (key: 'teamId')
                        // 2. Call API: /analytics/team/{teamId}/player/{userId}/attendance
                        // 3. Parse response and populate playerAnalytics.value with AttendanceSummary data
                        // 4. The data contains: sessionStats.training.attendanceRate, matchStats.attendanceRate, etc.
                        analytics: controller.playerAnalytics.value,
                        onAddInjury: (ctx) => _showAddInjuryDialog(ctx),
                        onAddFitnessTest: (ctx) =>
                            _showAddFitnessTestDialog(ctx),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Transform.translate(
                        offset: Offset(0, -16.h),
                        child: Column(
                          children: [
                            FitnessTestResultsSection(
                              profile: profile,
                              onAddFitnessTest: () =>
                                  _showAddFitnessTestDialog(context),
                              onRefresh: () =>
                                  controller.fetchUserProfile(playerId),
                            ),

                            SizedBox(height: 14.h),
                            InjuriesSection(
                              profile: profile,
                              onAddInjury: () => _showAddInjuryDialog(context),
                            ),
                            if (profile.myCreatedTeams != null &&
                                profile.myCreatedTeams!.isNotEmpty)
                              TeamsCreatedSection(
                                teams: profile.myCreatedTeams!,
                              ),
                            if (profile.parentOf != null &&
                                profile.parentOf!.isNotEmpty)
                              ParentOfSection(children: profile.parentOf!),
                            SizedBox(height: 24.h),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.r, color: Colors.red[300]),
          SizedBox(height: 16.h),
          Text(
            controller.errorMessage.value,
            style: TextStyle(
              color: Colors.red,
              fontSize: 14.sp,
              fontFamily: 'Poppins',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImage() {
    return Container(
      width: double.infinity,
      height: 160.h,
      decoration: BoxDecoration(
        color: AppColors.secondaryColor,
        image: DecorationImage(
          image: AssetImage(AppImages.bgCircle),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  void _showAddInjuryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AddInjuryDialog(controller: controller);
      },
    );
  }

  void _showAddFitnessTestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AddFitnessTestDialog(controller: controller);
      },
    );
  }
}
