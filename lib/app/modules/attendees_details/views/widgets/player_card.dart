import 'package:bikelog_strive_app/app/data/models/attendance_model.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/controllers/attendees_details_controller.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/edit_attendance_dialog.dart';
import 'package:bikelog_strive_app/app/modules/attendees_details/views/widgets/player_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/utils/utils.dart';

class PlayerCard extends StatelessWidget {
  final AttendanceModel attendance;

  const PlayerCard({super.key, required this.attendance});

  @override
  Widget build(BuildContext context) {
    final player = attendance.player;
    final status = attendance.isAttending == null
        ? 'Pending'
        : (attendance.isAttending == true ? 'Attending' : 'Not Attending');

    return Container(
      margin: EdgeInsets.only(bottom: 15.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFFFD6A7).withAlpha(128)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFFFF9F5),
            const Color(0xFFFFE5D9).withAlpha(78),
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 48.r,
            width: 48.r,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipOval(
              child: Icon(Icons.person, size: 30.r, color: Colors.grey[400]),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  player?.fullName ?? 'Unknown Player',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    color: const Color(0xFF1D2939),
                  ),
                ),
                SizedBox(height: 4.h),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Utils.primaryButton(
                    context: context,
                    width: 70.w,
                    height: 26.h,
                    radius: 20.r,
                    borderColor: const Color(0xFF1447E6).withAlpha(28),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.edit_note,
                          color: const Color(0xFF1447E6),
                          size: 14.r,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1447E6),
                          ),
                        ),
                      ],
                    ),
                    onTap: () async {
                      final result = await showEditAttendanceDialog(
                        context,
                        playerName: player?.fullName ?? 'Unknown Player',
                        position: 'Forward',
                        currentStatus: attendance.isAttending == null
                            ? null
                            : (attendance.isAttending == true
                                  ? 'attending'
                                  : 'not-attending'),
                        currentReason: attendance.absenceReason,
                      );

                      if (result != null && result is Map) {
                        final controller =
                            Get.find<AttendeesDetailsController>();
                        final bool? isAttending =
                            result['status'] == 'attending'
                            ? true
                            : (result['status'] == 'not-attending'
                                  ? false
                                  : null);

                        controller.updatePlayerAttendance(
                          attendance.id ?? '',
                          isAttending,
                          result['reason'],
                        );
                      }
                    },
                  ),
                ),
                if (attendance.isAttending == false &&
                    attendance.absenceReason != null &&
                    attendance.absenceReason!.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 8.h),
                    child: Text(
                      'Reason: ${attendance.absenceReason}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.orange[800],
                        fontStyle: FontStyle.italic,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [PlayerStatusChip(title: status)],
          ),
        ],
      ),
    );
  }
}
