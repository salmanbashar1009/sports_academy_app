import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/calender_controller.dart';


class CalendarGridWidget extends StatelessWidget {
  final CalenderController controller;

  const CalendarGridWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
      children: List.generate(
        controller.calendarDays.length ~/ 7,
            (weekIndex) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              7,
                  (dayIndex) {
                final index = weekIndex * 7 + dayIndex;
                final day = controller.calendarDays[index];
                return _buildDayCell(day);
              },
            ),
          ),
        ),
      ),
    ));
  }

  Widget _buildDayCell(Map<String, dynamic> day) {
    final isCurrentMonth = day['isCurrentMonth'] as bool;
    final dayNumber = day['day'] as int;
    final hasTraining = day['hasTraining'] as bool;
    final hasGym = day['hasGym'] as bool;
    final hasMatch = day['hasMatch'] as bool;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: hasTraining
            ? const Color(0xFF4CAF50)
            : hasGym
            ? const Color(0xFFFFC107)
            : hasMatch
            ? const Color(0xFF2196F3)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        dayNumber.toString(),
        style: TextStyle(
          fontSize: 16,
          color: (hasTraining || hasGym || hasMatch)
              ? Colors.white
              : isCurrentMonth
              ? Colors.black
              : Colors.grey[400],
          fontWeight: (hasTraining || hasGym || hasMatch)
              ? FontWeight.w600
              : FontWeight.normal,
        ),
      ),
    );
  }
}