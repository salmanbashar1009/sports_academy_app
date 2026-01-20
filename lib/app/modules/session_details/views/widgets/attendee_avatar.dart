import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../data/models/session_details/attendee_model.dart';

class AttendeeAvatar extends StatelessWidget {
  final Attendee attendee;

  const AttendeeAvatar({super.key, required this.attendee});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [
            Container(
              width: 65.h,
              height: 65.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade200,
                image: Utils.isValidImageUrl(attendee.imageUrl)
                    ? DecorationImage(
                        image: NetworkImage(attendee.imageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: !Utils.isValidImageUrl(attendee.imageUrl)
                  ? Icon(Icons.person, color: Colors.grey.shade600, size: 40.r)
                  : null,
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 16.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: _getStatusColor(),
                  shape: BoxShape.circle,
                ),
                child: _getStatusIcon(),
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        Text(
          attendee.name,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.greyColor),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (attendee.status) {
      case AttendeeStatus.confirmed:
        return const Color(0xFF16A34A);
      case AttendeeStatus.pending:
        return const Color(0xFFF59E0B);
      case AttendeeStatus.declined:
        return const Color(0xFFE62644);
    }
  }

  Widget _getStatusIcon() {
    switch (attendee.status) {
      case AttendeeStatus.confirmed:
        return Icon(Icons.check, size: 14.r, color: Colors.white);
      case AttendeeStatus.pending:
        return Icon(Icons.access_time, size: 14.r, color: Colors.white);
      case AttendeeStatus.declined:
        return Icon(Icons.close, size: 14.r, color: Colors.white);
    }
  }
}
