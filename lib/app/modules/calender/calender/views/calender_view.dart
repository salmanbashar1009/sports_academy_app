import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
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
import 'recovery_screen.dart';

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
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              SizedBox(height: 16.h),
              // Toggle Button (Always Visible)
              Center(child: ToggleButtonWidget(controller: controller)),
              const SizedBox(height: 24),

              Obx(() {
                if (controller.isMonthView.value) {
                  // Month View
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: LegendWidget(
                            sessionTypes: controller.getActiveSessionTypes(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      CalendarHeaderWidget(controller: controller),
                      const SizedBox(height: 16),
                      const WeekdayLabelsWidget(),
                      const SizedBox(height: 8),
                      // Show loading indicator while fetching sessions
                      Obx(() {
                        if (controller.isLoading.value) {
                          return const Padding(
                            padding: EdgeInsets.all(24.0),
                            child: CircularProgressIndicator(),
                          );
                        }
                        return CalendarGridWidget(controller: controller);
                      }),
                      const SizedBox(height: 24),

                      // Show selected date header with clear button
                      Obx(() {
                        if (controller.isDateSelected.value &&
                            controller.selectedDate.value != null) {
                          final selectedDay = controller.selectedDate.value!;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Sessions for ${selectedDay.day} ${_getMonthName(selectedDay.month)} ${selectedDay.year}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => controller.clearDateSelection(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.grey,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'Clear',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }),

                      // Sessions display
                      Obx(() {
                        // Only show sessions if a date is selected
                        if (!controller.isDateSelected.value) {
                          return const SizedBox.shrink();
                        }

                        // Get sessions for selected date
                        final sessionsToDisplay = controller
                            .getSelectedDateSessions();

                        if (sessionsToDisplay.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Text(
                              'No sessions scheduled for this date',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          );
                        }

                        // Display event cards dynamically
                        return Column(
                          children: sessionsToDisplay.map((session) {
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
                                color = AppColors.secondaryColor;
                                break;
                              case 'match':
                                icon = Icons.emoji_events;
                                color = const Color(0xFF2196F3);
                                break;
                              case 'recovery':
                                icon = Icons.self_improvement;
                                color = AppColors.tertiaryColor;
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
                                sessionType: session.type,
                                textColor: session.type.toLowerCase() == 'gym'
                                    ? Colors.white
                                    : Colors.black,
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
                                      builder: (context) =>
                                          GymCalendar(session: session),
                                    );
                                  } else if (session.type.toLowerCase() ==
                                      'match') {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) =>
                                          MatchCalendar(session: session),
                                    );
                                  } else if (session.type.toLowerCase() ==
                                      'recovery') {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) =>
                                          RecoveryCalendar(session: session),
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

  String _getMonthName(int month) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }
}
