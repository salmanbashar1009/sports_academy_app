import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/constants/app_colors.dart';

class PlayerCard1 extends StatelessWidget {
  final String playerName;
  final String position;
  final String profileImagePath;
  final String? stat1Label;
  final String? stat1Value;
  final String? stat2Label;
  final String? stat2Value;
  final String? stat3Label;
  final String? stat3Value;
  final VoidCallback? onViewAllPressed;
  final Color? gradientStartColor;
  final Color? gradientEndColor;

  const PlayerCard1({
    super.key,
    required this.playerName,
    required this.position,
    required this.profileImagePath,
    this.stat1Label,
    this.stat1Value,
    this.stat2Label,
    this.stat2Value,
    this.stat3Label,
    this.stat3Value,
    this.onViewAllPressed,
    this.gradientStartColor,
    this.gradientEndColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 15.r),
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (gradientStartColor ?? Color(0xff2F7FA6)).withAlpha(13),
                (gradientEndColor ?? Color(0xff2F7FA6)).withAlpha(77),
              ],
            ),
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(15.r),
            child: Column(
              children: [
                _buildPlayerHeader(context),
                SizedBox(height: 10.h),
                _buildStatsSection(context),
                _buildViewAllButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white70,
              width: 3.0,
            ),
            image: DecorationImage(
              image: AssetImage(profileImagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),
        SizedBox(width: 15.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              playerName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 19.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textColor,
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              position,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: AppColors.textColor.withAlpha(175),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    List<Widget> statWidgets = [];

    if (stat1Label != null && stat1Value != null) {
      statWidgets.add(_buildStatColumn(context, stat1Label!, stat1Value!));
    }

    if (stat2Label != null && stat2Value != null) {
      statWidgets.add(_buildStatColumn(context, stat2Label!, stat2Value!));
    }

    if (stat3Label != null && stat3Value != null) {
      statWidgets.add(_buildStatColumn(context, stat3Label!, stat3Value!));
    }

    if (statWidgets.isEmpty) {
      return SizedBox.shrink();
    }

    if (statWidgets.length == 1) {
      // 1 stat - aligned to left
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.0.r),
            child: Align(
              alignment: Alignment.centerLeft,
              child: statWidgets[0],
            ),
          ),
          SizedBox(height: 10.h),
        ],
      );
    }

    if (statWidgets.length == 2) {
      // 2 stats - space-between in one row
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.0.r),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: statWidgets,
            ),
          ),
          SizedBox(height: 10.h),
        ],
      );
    }

    // 3 stats - first 2 in row with space-between, 3rd aligned to left in 2nd row
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.0.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [statWidgets[0], statWidgets[1]],
          ),
        ),
        SizedBox(height: 10.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.0.r),
          child: Align(
            alignment: Alignment.centerLeft,
            child: statWidgets[2],
          ),
        ),
        SizedBox(height: 10.h),
      ],
    );
  }

  Widget _buildStatColumn(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 19.sp,
            fontWeight: FontWeight.w600,
            color:AppColors.textColor,
          ),
        ),
        SizedBox(height: 5.h),
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w400,
            color: AppColors.textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildViewAllButton(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: onViewAllPressed,
        child: Text(
          'View All',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.textColor,
          ),
        ),
      ),
    );
  }
}