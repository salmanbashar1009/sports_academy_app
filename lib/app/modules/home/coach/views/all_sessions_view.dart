import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/controllers/home_controller.dart';
import 'package:bikelog_strive_app/app/modules/home/coach/views/widgets/coach_parts/session_card_coach.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class AllSessionsView extends GetView<HomeController> {
  const AllSessionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // App bar using Utils
          Utils.buildAppBarTitle(
            context: context,
            title: 'All Sessions',
            subTitle: 'View all upcoming sessions',
            icon: Icons.calendar_today_outlined,
          ),
          // Sessions list
          Expanded(
            child: Obx(() {
              // Combine all sessions (training, gym, recovery)
              final allSessions = [
                ...controller.upcomingSessions,
                ...controller.trainingSessions,
                ...controller.gymSessions,
                ...controller.recoverySessions,
              ];

              // Sort by date (closest first)
              allSessions.sort((a, b) => a.dateTime.compareTo(b.dateTime));

              if (allSessions.isEmpty) {
                return Center(
                  child: Text(
                    'No upcoming sessions',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                itemCount: allSessions.length,
                itemBuilder: (context, index) {
                  final session = allSessions[index];
                  return SessionCard(
                    session: session,
                    index: index,
                    controller: controller,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
