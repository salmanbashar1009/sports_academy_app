import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/calender_controller.dart';

class CalendarGridWidget extends StatelessWidget {
  final CalenderController controller;

  const CalendarGridWidget({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Column(
        children: List.generate(
          controller.calendarDays.length ~/ 7,
          (weekIndex) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (dayIndex) {
                final index = weekIndex * 7 + dayIndex;
                final day = controller.calendarDays[index];
                final dayNumber = day['day'] as int;
                final isCurrentMonth = day['isCurrentMonth'] as bool;
                final isToday = isCurrentMonth && controller.isToday(dayNumber);
                return _buildDayCell(day, isToday);
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDayCell(Map<String, dynamic> day, bool isToday) {
    final isCurrentMonth = day['isCurrentMonth'] as bool;
    final dayNumber = day['day'] as int;
    final hasTraining = day['hasTraining'] as bool;
    final hasGym = day['hasGym'] as bool;
    final hasMatch = day['hasMatch'] as bool;
    final hasRecovery = day['hasRecovery'] as bool;

    // Determine the primary color based on session priority
    Color backgroundColor = Colors.transparent;
    bool hasSessions = false;

    if (hasTraining) {
      backgroundColor = const Color(0xFF4CAF50); // Green
      hasSessions = true;
    } else if (hasMatch) {
      backgroundColor = const Color(0xFF2196F3); // Blue
      hasSessions = true;
    } else if (hasGym) {
      backgroundColor = const Color(0xFFFFC107); // Yellow
      hasSessions = true;
    } else if (hasRecovery) {
      backgroundColor = const Color(0xFFFFC107); // Yellow
      hasSessions = true;
    }

    // If it's today and no sessions, highlight with border
    if (isToday && !hasSessions) {
      backgroundColor = const Color(0xFFFFF0E6); // Soft warm beige
    }

    // Count sessions for indicator
    int sessionCount = 0;
    if (hasTraining) sessionCount++;
    if (hasMatch) sessionCount++;
    if (hasGym) sessionCount++;
    if (hasRecovery) sessionCount++;

    return GestureDetector(
      onTap: hasSessions || isToday
          ? () {
              controller.selectDate(
                DateTime(
                  controller.currentDate.value.year,
                  controller.currentDate.value.month,
                  dayNumber,
                ),
              );
            }
          : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: backgroundColor,
              border: isToday && !hasSessions
                  ? Border.all(color: const Color(0xFFFF9F6A), width: 2)
                  : null,
              borderRadius: BorderRadius.circular(8),
              boxShadow: hasSessions
                  ? [
                      BoxShadow(
                        color: backgroundColor.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : [],
            ),
            alignment: Alignment.center,
            child: Text(
              dayNumber.toString(),
              style: TextStyle(
                fontSize: 16,
                color: hasSessions
                    ? Colors.black
                    : isCurrentMonth
                    ? Colors.black
                    : Colors.grey[400],
                fontWeight: hasSessions || isToday
                    ? FontWeight.w700
                    : FontWeight.normal,
              ),
            ),
          ),
          // Show indicator dots if multiple sessions
          if (sessionCount > 1)
            Positioned(
              bottom: 2,
              right: 2,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
