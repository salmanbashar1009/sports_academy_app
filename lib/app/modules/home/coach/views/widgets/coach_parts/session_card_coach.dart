import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_card_button_row.dart';
import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/constants/app_colors.dart';
import '../../../controllers/home_controller.dart';
import '../session_icon.dart';
import '../session_type_chip.dart';

class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.session,
    required this.index,
    required this.controller,
  });

  final UpcomingSession session;
  final int index;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    // Format datetime to readable format
    final dateFormatter = DateFormat('EEE, MMM d • h:mm a');
    final formattedDate = dateFormatter.format(session.dateTime);

    return Container(
      margin: EdgeInsets.only(bottom: 20.h, left: 10.w, right: 10.w),
      padding: EdgeInsets.only(bottom: 10.h),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.strokeColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SessionIcon(type: session.type),
              SessionTypeChip(type: session.type),
              SizedBox(
                width: 80.w,
                child: Text(
                  formattedDate,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              SizedBox(
                width: 90.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.location,
                      style: const TextStyle(fontSize: 14),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      session.opponent ?? 'TBD',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          SessionCardButtonRow(
            sessionIndex: index,
            controller: controller,
            session: session,
          ),
        ],
      ),
    );
  }
}
