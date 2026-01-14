import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/stat_card.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/widgets/upcoming_sessions_section.dart';
import 'package:bikelog_strive_app/app/modules/home/player/views/widgets/completed_sessions_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import '../controllers/player_controller.dart';

class PlayerView extends StatelessWidget {
  const PlayerView({super.key});
  @override
  Widget build(BuildContext context) {
    // Ensure controller is registered
    if (!Get.isRegistered<PlayerController>()) {
      Get.put(PlayerController());
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(60.h),
        child: Material(
          color: Colors.white,
          elevation: 2,
          child: SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25.r,

                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 30.r,
                      backgroundImage: AssetImage(
                        'assets/images/profile/Playerreq.jpg',
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Ivan Dsouza",
                        style: TextStyle(
                          color: Color(0xFF222222),
                          fontSize: 24.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: "Poppins",
                        ),
                      ),
                      Text(
                        "Next session: 3h 25m",
                        style: TextStyle(
                          color: Color(0xFF697282),
                          fontSize: 10.sp,
                          fontFamily: "Poppins",
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Color(0xFFBABABB),
                      borderRadius: BorderRadius.circular(10.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8.r,
                          offset: Offset(0, 4.h),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.notifications_none,
                      size: 20.r,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 10.h),

            /// attendance summary title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '🤾‍♀️Attendance Summary',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: 10.h),

            /// stat tiles row : show data based on the user role
            StatCardRow(),
            SizedBox(height: 30.h),

            ///Upcoming session block
            UpcomingSessionsSection(),
            SizedBox(height: 30.h),

            ///Completed session block
            CompletedSessionsSection(),
            SizedBox(height: 100.h),
          ],
        ),
      ),
    );
  }
}
