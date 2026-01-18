import 'package:bikelog_strive_app/app/modules/calender/calender/views/weekly%20screen.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/calendar_grid_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/calendar_header_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/event_card_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/legend_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/toggle_button_widget.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/views/widgets/weekday_labels_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter/material.dart';

import 'package:get/get.dart';
import '../../../../core/utils/utils.dart';
import '../controllers/calender_controller.dart';
import 'evining_training.dart';
import 'match_screen.dart';
import 'gym_clander.dart';

class CalenderView extends GetView<CalenderController> {
  CalenderView({super.key});
  @override
  final CalenderController controller = Get.put(CalenderController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(70.h),
        child: Utils.buildAppBarTitle(
          context: context,
          title: "Team Calendar",
          icon: Icons.calendar_month,
          showBackButton: false,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Toggle Button (Always Visible)
              Center(child: ToggleButtonWidget(controller: controller)),
              const SizedBox(height: 24),

              Obx(() {
                if (controller.isMonthView.value) {
                  // Month View
                  return Column(
                    children: [
                      const LegendWidget(),
                      const SizedBox(height: 24),
                      CalendarHeaderWidget(controller: controller),
                      const SizedBox(height: 16),
                      const WeekdayLabelsWidget(),
                      const SizedBox(height: 8),
                      CalendarGridWidget(controller: controller),
                      const SizedBox(height: 24),

                      // Loading indicator
                      Obx(() {
                        if (controller.isLoading.value) {
                          return const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: CircularProgressIndicator(),
                          );
                        }

                        // Get today's sessions or sessions for the current selected day
                        final today = DateTime.now();
                        final sessionsToday = controller.getSessionsForDay(
                          today.day,
                        );

                        if (sessionsToday.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text(
                              'No sessions scheduled for today',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          );
                        }

                        // Display event cards dynamically
                        return Column(
                          children: sessionsToday.map((session) {
                            // Determine icon and color based on session type
                            IconData icon;
                            Color color;

                            switch (session.type.toLowerCase()) {
                              case 'training':
                                icon = Icons.fitness_center;
                                color = const Color(0xFF4CAF50);
                                break;
                              case 'gym':
                                icon = Icons.sports_soccer;
                                color = const Color(0xFFFFC107);
                                break;
                              case 'match':
                                icon = Icons.emoji_events;
                                color = const Color(0xFF2196F3);
                                break;
                              case 'recovery':
                                icon = Icons.self_improvement;
                                color = const Color(0xFF9C27B0);
                                break;
                              default:
                                icon = Icons.event;
                                color = Colors.grey;
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: EventCardWidget(
                                icon: icon,
                                color: color,
                                title: '${session.type.toUpperCase()}:',
                                time: session.timeRange,
                                location: session.getDisplayLocation(),
                                onTap: () {
                                  // Show appropriate bottom sheet based on session type
                                  if (session.type.toLowerCase() ==
                                      'training') {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) =>
                                          EventDetailsModal(session: session),
                                    );
                                  } else if (session.type.toLowerCase() ==
                                      'gym') {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) => GymCalendar(),
                                    );
                                  } else if (session.type.toLowerCase() ==
                                      'match') {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) => MatchCalendar(),
                                    );
                                  }
                                },
                              ),
                            );
                          }).toList(),
                        );
                      }),

                      const SizedBox(height: 24),
                      const SizedBox(height: 130),
                    ],
                  );
                } else {
                  // Weekly View
                  return WeeklyScheduleScreen();
                }
              }),
            ],
          ),
        ),
      ),
    );
  }
}
