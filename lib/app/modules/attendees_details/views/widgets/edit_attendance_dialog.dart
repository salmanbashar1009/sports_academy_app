import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/shared_widgets/button_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/utils.dart';

class EditAttendanceDialog extends StatefulWidget {
  final String playerName;
  final String position;
  final String currentStatus;

  const EditAttendanceDialog({
    super.key,
    required this.playerName,
    required this.position,
    this.currentStatus = 'Attending',
  });

  @override
  State<EditAttendanceDialog> createState() => _EditAttendanceDialogState();
}

class _EditAttendanceDialogState extends State<EditAttendanceDialog> {
  late String selectedStatus;

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.currentStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              'Edit Attendance',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8.h),

            // Divider
            Container(height: 1, color: Color(0xFF6C7278).withAlpha(128)),
            SizedBox(height: 12.h),
            // Player label
            Text(
              'Player',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.greyColor),
            ),

            // Player name
            Text(
              widget.playerName,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
                color: Color(0xFF101828),
              ),
            ),

            // Player position
            Text(
              'Forward',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.greyColor),
            ),

            SizedBox(height: 20.h),

            // Status label
            Text(
              'Status',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.greyColor),
            ),
            SizedBox(height: 16.h),

            // Dropdown
            Utils.customDropdownContainer(
              context: context,
              radius: 10.r,
              value: selectedStatus,
              items: ['Attending', 'Not Attending', 'Maybe'],
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    selectedStatus = newValue;
                  });
                }
              },
            ),
            SizedBox(height: 16.h),

            // Buttons
            Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                height: 32.h,
                width: 200.w,
                child: ButtonRow(
                  fontSize: 14.sp,
                  radius: 10.r,
                  lastButtonTitle: 'Save',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Usage example:
void showEditAttendanceDialog(BuildContext context) {
  showDialog(
    context: context,
    fullscreenDialog: true,
    builder: (BuildContext context) {
      return const EditAttendanceDialog(
        playerName: 'Emma Wilson',
        position: 'Forward',
        currentStatus: 'Attending',
      );
    },
  ).then((result) {
    if (result != null) {
      // Handle the saved status
      debugPrint('New status: $result');
    }
  });
}
