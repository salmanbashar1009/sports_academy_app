import 'package:bikelog_strive_app/app/modules/home/controllers/home_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class GradientProgressBar extends StatelessWidget {
  const GradientProgressBar({super.key, required this.controller, required this.index});

  final HomeController controller;
  final int index;

  @override
  Widget build(BuildContext context) {
    final player = controller.players[index];
    return Stack(
      children: [
        // Background bar
        Container(
          height: 8.h,
          decoration: BoxDecoration(
            color: Color(0xFFE5E7EB), // grey background
            borderRadius: BorderRadius.circular(99.r),
          ),
        ),

        // Foreground (gradient fill)
        LayoutBuilder(
          builder: (context, constraints) {
            final progressWidth = constraints.maxWidth * (player.attendance / 100);
            return Container(
              width: progressWidth,
              height: 8.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E546E), Color(0xFF5CC3F5)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(99.r),
              ),
            );
          },
        ),
      ],
    )
    ;
  }
}
