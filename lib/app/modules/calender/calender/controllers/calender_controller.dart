import 'package:get/get.dart';

class CalenderController extends GetxController {
  // Observable variables
  final isMonthView = true.obs;
  final currentDate = DateTime.now().obs;

  // Get current month and year as formatted strings
  String get currentMonthYear {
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
      'December'
    ];
    return '${months[currentDate.value.month - 1]} ${currentDate.value.year}';
  }

  // Generate calendar days for the current month
  List<Map<String, dynamic>> get calendarDays {
    final firstDayOfMonth =
    DateTime(currentDate.value.year, currentDate.value.month, 1);
    final lastDayOfMonth =
    DateTime(currentDate.value.year, currentDate.value.month + 1, 0);
    final startingWeekday = firstDayOfMonth.weekday % 7;

    final days = <Map<String, dynamic>>[];

    // Previous month days to fill the first week
    final prevMonthDays =
        DateTime(currentDate.value.year, currentDate.value.month, 0).day;
    for (int i = startingWeekday - 1; i >= 0; i--) {
      days.add({
        'day': prevMonthDays - i,
        'isCurrentMonth': false,
        'hasTraining': false,
        'hasGym': false,
        'hasMatch': false,
      });
    }

    // Current month days with events
    for (int i = 1; i <= lastDayOfMonth.day; i++) {
      days.add({
        'day': i,
        'isCurrentMonth': true,
        'hasTraining': _hasTrainingOnDay(i),
        'hasGym': _hasGymOnDay(i),
        'hasMatch': _hasMatchOnDay(i),
      });
    }

    // Next month days to complete the grid (6 weeks = 42 days)
    final remainingDays = 42 - days.length;
    for (int i = 1; i <= remainingDays; i++) {
      days.add({
        'day': i,
        'isCurrentMonth': false,
        'hasTraining': false,
        'hasGym': false,
        'hasMatch': false,
      });
    }

    return days;
  }

  // Check if a specific day has a training event
  bool _hasTrainingOnDay(int day) {
    // Add your logic here to check if the day has training
    // For now, matching the UI: day 3 has training
    return day == 3;
  }

  // Check if a specific day has a gym event
  bool _hasGymOnDay(int day) {
    // Add your logic here to check if the day has gym
    // For now, matching the UI: day 4 has gym
    return day == 4;
  }

  // Check if a specific day has a match event
  bool _hasMatchOnDay(int day) {
    // Add your logic here to check if the day has match
    // For now, matching the UI: day 5 has match
    return day == 5;
  }

  // Toggle between month and week view
  void setViewMode(bool isMonth) {
    isMonthView.value = isMonth;
  }

  // Navigate to previous month
  void previousMonth() {
    currentDate.value =
        DateTime(currentDate.value.year, currentDate.value.month - 1);
  }

  // Navigate to next month
  void nextMonth() {
    currentDate.value =
        DateTime(currentDate.value.year, currentDate.value.month + 1);
  }

  // Get events for a specific day (you can expand this)
  List<Map<String, dynamic>> getEventsForDay(int day) {
    final events = <Map<String, dynamic>>[];

    if (_hasTrainingOnDay(day)) {
      events.add({
        'type': 'training',
        'title': 'Training',
        'time': '6:00 PM - 7:30 PM',
        'location': 'Main Field',
      });
    }

    if (_hasGymOnDay(day)) {
      events.add({
        'type': 'gym',
        'title': 'GYM',
        'time': '7:00 AM - 8:30 AM',
        'location': 'GYM A',
      });
    }

    if (_hasMatchOnDay(day)) {
      events.add({
        'type': 'match',
        'title': 'Match',
        'time': '4:00 PM - 5:30 PM',
        'location': 'Main Field',
      });
    }

    return events;
  }

  // You can add methods to fetch events from API or database
  Future<void> fetchEvents() async {
    // TODO: Implement API call to fetch events
    // Example:
    // final response = await apiService.getEvents(
    //   month: currentDate.value.month,
    //   year: currentDate.value.year,
    // );
    // Update the calendar with fetched events
  }

  // Select a specific date
  void selectDate(DateTime date) {
    currentDate.value = date;
  }

  // Check if a date is today
  bool isToday(int day) {
    final today = DateTime.now();
    return currentDate.value.year == today.year &&
        currentDate.value.month == today.month &&
        day == today.day;
  }

  @override
  void onInit() {
    super.onInit();
    // You can fetch initial events here
    // fetchEvents();
  }

  @override
  void onClose() {
    // Clean up resources if needed
    super.onClose();
  }
}