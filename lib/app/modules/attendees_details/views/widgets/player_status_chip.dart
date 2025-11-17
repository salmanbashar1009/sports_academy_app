import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PlayerStatusChip extends StatelessWidget {
  final String title;

  const PlayerStatusChip({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getColorsForStatus(title);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors.gradientColors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w400,
          color: colors.textColor,
        ),
      ),
    );
  }

  StatusColors _getColorsForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'attending':
        return StatusColors(
          gradientColors: [
            const Color(0xFFA8D5B0),
            const Color(0xFFD4EDDA),
          ],
          textColor: const Color(0xFF0D542B),
        );
      case 'pending':
        return StatusColors(
          gradientColors: [
            const Color(0xFFF5A10D),
            const Color(0xFFFBBF24),
          ],
          textColor: AppColors.textColor,
        );
      case 'not attending':
        return StatusColors(
          gradientColors: [
            const Color(0xFFE62644).withAlpha(128),
            const Color(0xFFE62644).withAlpha(28),

          ],
          textColor: const Color(0xFFE62644),
        );
      default:
        return StatusColors(
          gradientColors: [
            const Color(0xFFE0E0E0),
            const Color(0xFFCCCCCC),
          ],
          textColor: Colors.black,
        );
    }
  }
}

class StatusColors {
  final List<Color> gradientColors;
  final Color textColor;

  StatusColors({
    required this.gradientColors,
    required this.textColor,
  });
}