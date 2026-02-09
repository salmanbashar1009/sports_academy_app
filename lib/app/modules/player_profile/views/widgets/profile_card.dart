import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/player_analytics_model.dart';

class ProfileCard extends StatelessWidget {
  final dynamic profile;
  final PlayerAnalytics? analytics;
  final Function(BuildContext) onAddInjury;
  final Function(BuildContext) onAddFitnessTest;

  const ProfileCard({
    super.key,
    required this.profile,
    this.analytics,
    required this.onAddInjury,
    required this.onAddFitnessTest,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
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
                      _buildAvatar(context),
                      SizedBox(height: 12.h),
                      if (profile.position != null) ...[
                        _buildPositionBadge(),
                        SizedBox(height: 8.h),
                      ],
                      _buildName(),
                      SizedBox(height: 4.h),
                      if (profile.email != null) _buildEmail(),
                    ],
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, -16.h),
                  child: _buildStatCards(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    return Container(
      height: 100.h,
      width: 100.h,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.secondaryColor, width: 3.w),
        shape: BoxShape.circle,
        color: Colors.grey.shade200,
      ),
      child: Utils.isValidImageUrl(profile.imageUrl)
          ? ClipOval(
              child: Image.network(
                profile.imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(Icons.person, size: 50.r, color: Colors.grey);
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) {
                    return child;
                  }
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
              ),
            )
          : Icon(Icons.person, size: 50.r, color: Colors.grey),
    );
  }

  Widget _buildPositionBadge() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.secondaryColor,
        borderRadius: BorderRadius.circular(20.r),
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
    );
  }

  Widget _buildName() {
    final firstName = profile.firstName ?? '';
    final lastName = profile.lastName ?? '';
    final fullName = '$firstName $lastName'.trim();

    return Text(
      fullName.isEmpty ? 'No name' : fullName,
      style: TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
    );
  }

  Widget _buildEmail() {
    return Text(
      profile.email!,
      style: TextStyle(
        fontSize: 12.sp,
        color: Colors.grey,
        fontFamily: 'Poppins',
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildStatCards() {
    // ⚠️ PROBLEM: These show 'N/A' because analytics is NULL or empty
    // The values default to 'N/A' when analytics?.attendanceSummary.xxx is null
    final trainingAttendance =
        analytics?.attendanceSummary.trainingAttendance.displayPercentage ??
        'N/A'; // Shows N/A when analytics is null
    final matchAttendance =
        analytics?.attendanceSummary.matchAttendance.displayPercentage ??
        'N/A'; // Shows N/A when analytics is null
    final personalSessions =
        analytics?.personalSessions.toString() ??
        'N/A'; // Shows N/A when analytics is null

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatCard(
          trainingAttendance,
          'Training\nAttendance',
        ), // Currently: N/A
        _buildStatCard(matchAttendance, 'Match\nAttendance'), // Currently: N/A
        _buildStatCard(
          personalSessions,
          'Personal\nSessions',
        ), // Currently: N/A
      ],
    );
  }

  Widget _buildStatCard(String value, String label) {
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
