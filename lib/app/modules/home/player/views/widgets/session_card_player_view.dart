import 'package:bikelog_strive_app/app/data/models/add_new_session/upcoming_session_model.dart';
import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../coach/views/widgets/session_icon.dart';
import '../../../coach/views/widgets/session_type_chip.dart';

class SessionCardPlayerView extends StatelessWidget {
  const SessionCardPlayerView({
    super.key,
    required this.session,
    required this.index,
  });

  final UpcomingSession session;
  final int index;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Session header with icon, type, date
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SessionIcon(type: session.type),
              SessionTypeChip(type: session.type),
              SizedBox(
                width: 90.w,
                child: Text(
                  formattedDate,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          /// Session details: location and opponent
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Location',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    session.location,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Opponent',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                      fontSize: 12.sp,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    session.opponent ?? 'TBD',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),

          /// View button for player
          SizedBox(
            width: double.infinity,
            height: 40.h,
            child: ElevatedButton(
              onPressed: () {
                debugPrint(
                  '🔗 Navigating to session details - ID: ${session.id}',
                );
                if (session.id.isEmpty) {
                  debugPrint('❌ Session ID is empty! Cannot navigate');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Error: Session ID missing')),
                  );
                  return;
                }
                final route = Routes.PLAYER_SESSION_DETAILS.replaceAll(
                  ':sessionId',
                  session.id,
                );
                debugPrint('🔗 Final route: $route');
                Get.toNamed(route);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'View Session',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
