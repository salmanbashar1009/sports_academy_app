import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_icons.dart'; // update this import as needed

class SessionIcon extends StatelessWidget {
  final String type;

  const SessionIcon({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    String iconPath;
    List<Color> colors = [];

    switch (type) {
      case 'Training':
        iconPath = AppIcons.trainingIcon;
        colors = [const Color(0xFFD4E4ED), const Color(0xFFA8C7DC)];
        break;

      case 'Match':
        iconPath = AppIcons.matchIcon;
        colors = [const Color(0xFFD4EDDA), const Color(0xFFA8D5B0)];
        break;

      case 'Personal':
        iconPath = AppIcons.personalIcon;
        colors = [
          const Color(0xFF7C186E).withAlpha(13),
          const Color(0xFF7C186E).withAlpha(125),
        ];
        break;

      case 'Match vs Rebels':
        iconPath = AppIcons.rebelsIcon;
        colors = [
          const Color(0xFFFF9800).withAlpha(13),
          const Color(0xFFFF9880).withAlpha(125),
        ];
        break;

      default:
        iconPath = '';
        colors = [Colors.grey.shade200, Colors.grey.shade400];
    }

    return Container(
      width: 30.w,
      height: 30.h,
      padding: EdgeInsets.all(5.r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: iconPath.isNotEmpty
          ? Image.asset(iconPath)
          : const Icon(Icons.help_outline, size: 16, color: Colors.grey),
    );
  }
}
