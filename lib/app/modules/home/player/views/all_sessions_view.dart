import 'package:bikelog_strive_app/app/modules/home/player/views/widgets/session_card_player_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/player_controller.dart';

class AllSessionsView extends StatefulWidget {
  final String sessionType; // 'upcoming' or 'completed'

  const AllSessionsView({super.key, required this.sessionType});

  @override
  State<AllSessionsView> createState() => _AllSessionsViewState();
}

class _AllSessionsViewState extends State<AllSessionsView> {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlayerController>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.sessionType == 'upcoming'
              ? 'Upcoming Sessions'
              : 'Completed Sessions',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Obx(() {
            // Get sessions based on type
            final allSessions = widget.sessionType == 'upcoming'
                ? controller.upcomingSessions.toList()
                : controller.completedSessions.toList();

            // Sort appropriately
            if (widget.sessionType == 'upcoming') {
              allSessions.sort((a, b) => a.dateTime.compareTo(b.dateTime));
            } else {
              allSessions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
            }

            if (allSessions.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 50.h),
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_busy,
                        size: 64.r,
                        color: Colors.grey[300],
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        widget.sessionType == 'upcoming'
                            ? 'No upcoming sessions'
                            : 'No completed sessions',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16.sp,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: allSessions.length,
              itemBuilder: (context, index) {
                final session = allSessions[index];
                return SessionCardPlayerView(session: session, index: index);
              },
            );
          }),
        ),
      ),
    );
  }
}
