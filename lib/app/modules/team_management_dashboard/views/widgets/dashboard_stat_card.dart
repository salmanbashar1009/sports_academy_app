import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DashboardStatCard extends StatelessWidget {
  const DashboardStatCard(this.title, this.value, this.icon, {super.key});

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin:_getMargin(title),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        gradient: _getGradientColor(title),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 10.sp,color: _getTextColor(title)),
              ),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 16.sp,color: _getValueAndIconColor(title)),
              ),
            ],
          ),
          SizedBox(height: 8),
          Container(
            width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(153),
              ),
              child: Icon(icon, color: _getValueAndIconColor(title), size: 16.r)),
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
            colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)]);
      case 'Active Players':
        return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD4EDDA), Color(0xFFEDF7EF)]);
      case 'Avg Attendance':
        return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE5D9), Color(0xFFFFF5F0)]);
      default:
        return LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE5D4ED), Color(0xFFF5EEFA)]);
    }
  }

  Color _getTextColor(String title){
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

  Color _getValueAndIconColor(String title){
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

  EdgeInsets _getMargin(String title) {
    switch (title) {
    case 'Total Sessions':
      return EdgeInsets.only(left: 6.w);
      case 'Active Players':
    return EdgeInsets.zero;
      case 'Avg Attendance':
    return EdgeInsets.only(right: 6.w);
      default:
        return EdgeInsets.zero;
    }
  }
}
