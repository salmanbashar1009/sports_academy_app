import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/calender_controller.dart';
import '../../../../data/models/calendar/EventWeekModel.dart';
import '../models/calendar_session_model.dart';

class WeeklyScheduleController extends GetxController {
  final CalenderController _calendarController = Get.find<CalenderController>();

  // Observable list of events
  final RxList<EventWeekModel> events = <EventWeekModel>[].obs;

  // Selected event for details
  final Rx<EventWeekModel?> selectedEvent = Rx<EventWeekModel?>(null);

  // Loading state (sync with calendar controller)
  RxBool get isLoading => _calendarController.isLoading;

  // Week range text for display
  String get weekRangeText {
    final currentDate = _calendarController.currentDate.value;
    final weekStart = currentDate.subtract(
      Duration(days: currentDate.weekday % 7),
    );
    final weekEnd = weekStart.add(const Duration(days: 6));

    if (weekStart.month == weekEnd.month) {
      return '${_getMonthName(weekStart.month)} ${weekStart.day} - ${weekEnd.day}, ${weekStart.year}';
    } else {
      return '${_getMonthName(weekStart.month)} ${weekStart.day} - ${_getMonthName(weekEnd.month)} ${weekEnd.day}, ${weekStart.year}';
    }
  }

  @override
  void onInit() {
    super.onInit();
    // Watch for session changes in the main calendar controller
    ever(_calendarController.sessions, (_) => _updateEvents());
    ever(_calendarController.currentDate, (_) => _updateEvents());
    _updateEvents();
  }

  // Update events list from calendar sessions
  void _updateEvents() {
    final sessions = _calendarController.sessions;
    final currentDate = _calendarController.currentDate.value;

    final weekEvents = <EventWeekModel>[];
    final daysOfWeek = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    // Get start of week (Sunday) for the current calendar date
    final weekStart = currentDate.subtract(
      Duration(days: currentDate.weekday % 7),
    );

    // Initialize all 7 days of the week
    final weekDates = <int, DateTime>{}; // day of year -> DateTime
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final dayName = daysOfWeek[i];
      final formattedDate = '${date.day} ${_getMonthName(date.month)}';

      // Use a unique key for date matching: year * 1000 + dayOfYear
      final dayKey = date.year * 1000 + _getDayOfYear(date);
      weekDates[dayKey] = date;

      weekEvents.add(
        EventWeekModel(day: dayName, date: formattedDate, sessions: []),
      );
    }

    // Add sessions to corresponding days
    for (final session in sessions) {
      final dayKey = session.date.year * 1000 + _getDayOfYear(session.date);

      if (weekDates.containsKey(dayKey)) {
        final date = weekDates[dayKey]!;
        final eventIndex = weekEvents.indexWhere(
          (e) =>
              e.date == '${date.day} ${_getMonthName(date.month)}' &&
              e.day == daysOfWeek[date.weekday % 7],
        );

        if (eventIndex != -1) {
          weekEvents[eventIndex].sessions.add(session);
        }
      }
    }

    // Sort sessions by time for each day
    for (var event in weekEvents) {
      event.sessions.sort((a, b) {
        if (a.startTime == null) return 1;
        if (b.startTime == null) return -1;
        return a.startTime!.compareTo(b.startTime!);
      });
    }

    events.value = weekEvents;
  }

  int _getDayOfYear(DateTime date) {
    return date.difference(DateTime(date.year, 1, 1)).inDays + 1;
  }

  // Get color for session type
  Color getSessionColor(String type) {
    switch (type.toLowerCase()) {
      case 'training':
        return const Color(0xFF2F7FA6);
      case 'match':
        return const Color(0xFF2F7FA6);
      case 'gym':
        return const Color(0xFF2F7FA6);
      case 'recovery':
        return const Color(0xFF2F7FA6);
      default:
        return Colors.grey;
    }
  }

  // Format session type display name
  String formatSessionType(String type) {
    switch (type.toLowerCase()) {
      case 'training':
        return 'Training';
      case 'gym':
        return 'GYM';
      case 'match':
        return 'Match';
      case 'recovery':
        return 'Recovery';
      default:
        return type.toUpperCase();
    }
  }

  // Get month name
  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  // Handle event tap - delegate to main controller for navigation
  void onEventTap(CalendarSession session) {
    _calendarController.viewSession(session);
  }
}
