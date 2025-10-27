import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatCardRow extends StatelessWidget {
  const StatCardRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 3.w,
        children: [
          Utils.statCard(
            context: context,
            title: 'Total Sessions',
            value: '5',
            icon: Icons.calendar_today_outlined,
            gradient: _getGradientColor('Total Sessions'),
            textColor: _getTextColor('Total Sessions'),
            valueAndIconColor: _getValueAndIconColor('Total Sessions'),
            margin: _getMargin('Total Sessions')
          ),
          Utils.statCard(
            title: 'Active Players',
            value: '15',
            icon: Icons.people_outline,
            context: context,
            gradient: _getGradientColor("Active Players"),
            textColor: _getTextColor("Active Players"),
            valueAndIconColor: _getValueAndIconColor("Active Players"),
            margin: _getMargin('Active Players')
          ),
          Utils.statCard(
            title: 'Avg Attendance',
            value: '15',
            icon: Icons.people_outline,
            context: context,
            gradient: _getGradientColor('Avg Attendance'),
            textColor: _getTextColor('Avg Attendance'),
            valueAndIconColor: _getValueAndIconColor('Avg Attendance'),
              margin: _getMargin('Avg Attendance')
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
