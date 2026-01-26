import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SessionIcon extends StatelessWidget {
  final String type;
  final String? sport;

  const SessionIcon({super.key, required this.type, this.sport});

  @override
  Widget build(BuildContext context) {
    IconData? iconData;
    List<Color> colors = [];
    bool useImage = false;

    switch (type) {
      case 'Training':
        iconData = Icons.directions_run_rounded;
        colors = [const Color(0xFFD4E4ED), const Color(0xFFA8C7DC)];
        break;

      case 'Match':
        useImage = true;
        colors = [const Color(0xFFD4EDDA), const Color(0xFFA8D5B0)];
        break;

      case 'Personal':
        iconData = Icons.person_outline_rounded;
        colors = [
          const Color(0xFF7C186E).withAlpha(13),
          const Color(0xFF7C186E).withAlpha(125),
        ];
        break;

      case 'GYM':
        iconData = Icons.fitness_center_rounded;
        colors = [const Color(0xFFFFE4D4), const Color(0xFFFFBFA8)];
        break;

      case 'Recovery':
        iconData = Icons.spa_rounded;
        colors = [const Color(0xFFD4E4ED), const Color(0xFFA8C7DC)];
        break;

      case 'Match vs Rebels':
        iconData = Icons.sports_rounded;
        colors = [
          const Color(0xFFFF9800).withAlpha(13),
          const Color(0xFFFF9880).withAlpha(125),
        ];
        break;

      default:
        iconData = Icons.sports_rounded;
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
      child: useImage
          ? Image.asset('assets/icons/sports1.png', fit: BoxFit.contain)
          : Icon(iconData, size: 16.sp, color: Colors.white),
    );
  }
}
