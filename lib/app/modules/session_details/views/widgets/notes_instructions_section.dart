import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';

class NotesInstructionsSection extends StatelessWidget {
  final String notes;

  const NotesInstructionsSection({super.key, required this.notes});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notes / Instructions',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            notes.isNotEmpty ? notes : 'No notes available',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: AppColors.greyColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
