import 'package:bikelog_strive_app/app/core/constants/app_images.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/player_profile_controller.dart';

class PlayerProfileView extends GetView<PlayerProfileController> {
  const PlayerProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // Extract playerId from query parameters
    final playerId =
        Get.parameters['playerId'] ??
        Get.find<PlayerProfileController>().playerId;

    debugPrint('📋 PlayerProfileView - playerId: "$playerId"');

    // Fetch profile when page loads
    Future.microtask(() => controller.fetchUserProfile(playerId));

    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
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

        final profile = controller.userProfile.value;

        if (profile == null) {
          return const Center(child: Text('No profile data available'));
        }

        return Column(
          children: [
            // Header with AppBar
            Container(
              color: AppColors.secondaryColor,
              padding: EdgeInsets.only(
                top: 16.h,
                left: 16.w,
                right: 16.w,
                bottom: 24.h,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        'Player Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 48.w),
                ],
              ),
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
                                  child: Column(
                                    children: [
                                      // Avatar
                                      Container(
                                        height: 100.h,
                                        width: 100.h,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColors.secondaryColor,
                                            width: 3.w,
                                          ),
                                          shape: BoxShape.circle,
                                          color: Colors.grey.shade200,
                                          image:
                                              Utils.isValidImageUrl(
                                                profile.imageUrl,
                                              )
                                              ? DecorationImage(
                                                  image: NetworkImage(
                                                    profile.imageUrl!,
                                                  ),
                                                  fit: BoxFit.cover,
                                                )
                                              : null,
                                        ),
                                        child:
                                            !Utils.isValidImageUrl(
                                              profile.imageUrl,
                                            )
                                            ? Icon(
                                                Icons.person,
                                                size: 50.r,
                                                color: Colors.grey,
                                              )
                                            : null,
                                      ),
                                      SizedBox(height: 8.h),
                                      // Position
                                      if (profile.position != null)
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12.w,
                                            vertical: 4.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.secondaryColor,
                                            borderRadius: BorderRadius.circular(
                                              20.r,
                                            ),
                                          ),
                                          child: Text(
                                            profile.position!,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w500,
                                              fontFamily: 'Poppins',
                                            ),
                                          ),
                                        ),
                                      SizedBox(height: 4.h),
                                      Text(
                                        '${profile.firstName ?? ''} ${profile.lastName ?? ''}'
                                                .trim()
                                                .isEmpty
                                            ? 'No name'
                                            : '${profile.firstName ?? ''} ${profile.lastName ?? ''.trim()}',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      // Email
                                      if (profile.email != null)
                                        Text(
                                          profile.email!,
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.grey,
                                            fontFamily: 'Poppins',
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                    ],
                                  ),
                                ),
                                Transform.translate(
                                  offset: Offset(0, -16.h),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildStatCard(
                                        context,
                                        profile.trainingAttendance
                                                ?.toString() ??
                                            'N/A',
                                        'Training\nAttendance',
                                      ),
                                      _buildStatCard(
                                        context,
                                        profile.matchAttendance?.toString() ??
                                            'N/A',
                                        'Match\nAttendance',
                                      ),
                                      _buildStatCard(
                                        context,
                                        profile.personalSessions?.toString() ??
                                            'N/A',
                                        'Personal\nSessions',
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
                          SizedBox(height: 32.h),

                          // Injuries Section
                          if (profile.injuries != null &&
                              profile.injuries!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Injuries',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                SizedBox(height: 12.h),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: profile.injuries!.length,
                                  itemBuilder: (context, index) {
                                    final injury = profile.injuries![index];
                                    return Container(
                                      margin: EdgeInsets.only(bottom: 8.h),
                                      padding: EdgeInsets.all(12.w),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.red.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                        color: Colors.red.shade50,
                                      ),
                                      child: Text(
                                        injury.toString(),
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          color: Colors.red.shade900,
                                          fontWeight: FontWeight.w500,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: 24.h),
                              ],
                            ),

                          // Fitness Test Results
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fitness Test Results',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: 12.h),
                              if (profile.fitnessTestResults != null &&
                                  profile.fitnessTestResults!.isNotEmpty)
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: profile.fitnessTestResults!.length,
                                  itemBuilder: (context, index) {
                                    final test =
                                        profile.fitnessTestResults![index];
                                    return Container(
                                      margin: EdgeInsets.only(bottom: 8.h),
                                      padding: EdgeInsets.all(12.w),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.grey.shade300,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          8.r,
                                        ),
                                      ),
                                      child: Text(
                                        test.toString(),
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          color: Colors.black87,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                    );
                                  },
                                )
                              else
                                Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                    borderRadius: BorderRadius.circular(8.r),
                                    color: Colors.grey.shade50,
                                  ),
                                  child: Text(
                                    'No fitness test results yet',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: Colors.grey.shade600,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              SizedBox(height: 24.h),
                            ],
                          ),

                          // Teams Created
                          if (profile.myCreatedTeams != null &&
                              profile.myCreatedTeams!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Teams Created',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                SizedBox(height: 12.h),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: profile.myCreatedTeams!.length,
                                  itemBuilder: (context, index) {
                                    final team = profile.myCreatedTeams![index];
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
                                                fontFamily: 'Poppins',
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
                            ),

                          // Parent Of
                          if (profile.parentOf != null &&
                              profile.parentOf!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Parent Of',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                SizedBox(height: 12.h),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: profile.parentOf!.length,
                                  itemBuilder: (context, index) {
                                    final child = profile.parentOf![index];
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
                                                fontFamily: 'Poppins',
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
                            ),

                          SizedBox(height: 24.h),
                        ],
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

  Widget _buildStatCard(BuildContext context, String value, String label) {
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
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.sp,
                color: Colors.grey.shade600,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
