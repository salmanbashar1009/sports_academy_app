import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/constants/app_icons.dart';

class StatCardRow extends StatelessWidget {
  const StatCardRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        spacing: 15.w,
        children: [
          Expanded(
            child: Utils.statCard(
              context: context,
              title: 'Training',
              value: '92%',
              imagePath: AppIcons.trainingIcon,
              gradient: _getGradientColor('Total Sessions'),
              textColor: _getTextColor('Total Sessions'),
              valueAndIconColor: _getValueAndIconColor('Total Sessions'),
              isViewButtonVisible: true,
              onTap: () {
                // Handle view button tap
              },
            ),
          ),
          Expanded(
            child: Utils.statCard(
              title: 'Matches',
              value: '75%',
              imagePath: AppIcons.rebelsIcon,
              context: context,
              gradient: _getGradientColor("Active Players"),
              textColor: _getTextColor("Active Players"),
              valueAndIconColor: _getValueAndIconColor("Active Players"),
              isViewButtonVisible: true,
              onTap: () {
                // Handle view button tap
              },
            ),
          ),
          Expanded(
            child: Utils.statCard(
              title: 'Personal',
              value: '12',
              imagePath: AppIcons.personal,
              context: context,
              gradient: _getGradientColor('Avg Attendance'),
              textColor: _getTextColor('Avg Attendance'),
              valueAndIconColor: _getValueAndIconColor('Avg Attendance'),
              isViewButtonVisible: true,
              onTap: () {
                // Handle view button tap
              },
            ),
          ),
        ],
      ),
    );
  }

  LinearGradient _getGradientColor(String title) {
    switch (title) {
      case 'Total Sessions':
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)],
        );
      case 'Active Players':
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD4EDDA), Color(0xFFEDF7EF)],
        );
      case 'Avg Attendance':
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE5D9), Color(0xFFFFF5F0)],
        );
      default:
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)],
        );
    }
  }

  Color _getTextColor(String title) {
    switch (title) {
      case 'Total Sessions':
        return Color(0xFF79573F).withAlpha(179);
      case 'Active Players':
        return Color(0xFF008236).withAlpha(179);
      case 'Avg Attendance':
        return Color(0xFFE62644).withAlpha(179);
      default:
        return Color(0xFF000000).withAlpha(179);
    }
  }

  Color _getValueAndIconColor(String title) {
    switch (title) {
      case 'Total Sessions':
        return Color(0xFF79573F);
      case 'Active Players':
        return Color(0xFF008236);
      case 'Avg Attendance':
        return Color(0xFFE62644);
      default:
        return Color(0xFF000000);
    }
  }

  // EdgeInsets _getMargin(String title) {
  //   switch (title) {
  //     case 'Total Sessions':
  //       return EdgeInsets.only(left: 6.w);
  //     case 'Active Players':
  //       return EdgeInsets.zero;
  //     case 'Avg Attendance':
  //       return EdgeInsets.only(right: 6.w);
  //     default:
  //       return EdgeInsets.zero;
  //   }
  // }
}
