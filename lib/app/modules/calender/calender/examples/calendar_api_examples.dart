// Example: How to set up and use the Calendar API

import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';
import 'package:bikelog_strive_app/app/modules/calender/calender/controllers/calender_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Example 1: Setting up team and player IDs after login
Future<void> setupAfterLogin(String teamId, String playerId) async {
  final storageService = StorageService();

  // Save IDs to storage
  await storageService.saveTeamId(teamId);
  await storageService.savePlayerId(playerId);

  debugPrint('✅ Team ID and Player ID saved to storage');
}

/// Example 2: Manually updating IDs in calendar
void updateCalendarIds() {
  final calendarController = Get.find<CalenderController>();

  // Update team ID
  calendarController.setTeamId('6911ba5a8a8cdc09a7b98909');

  // Update player ID (optional)
  calendarController.setPlayerId('6912c3b0beb0f2689dc8efe9');

  // Sessions will be automatically refetched
}

/// Example 3: Manually refresh sessions
void refreshSessions() {
  final calendarController = Get.find<CalenderController>();
  calendarController.fetchSessions();
}

/// Example 4: Get sessions for a specific day
void getSessionsForSpecificDay(int day) {
  final calendarController = Get.find<CalenderController>();
  final sessions = calendarController.getSessionsForDay(day);

  debugPrint('Sessions on day $day:');
  for (var session in sessions) {
    debugPrint(
      '- ${session.type}: ${session.timeRange} at ${session.location}',
    );
  }
}

/// Example 5: Check current state
void checkCalendarState() {
  final calendarController = Get.find<CalenderController>();

  debugPrint('Team ID: ${calendarController.teamId.value}');
  debugPrint('Player ID: ${calendarController.playerId.value}');
  debugPrint('Current Month: ${calendarController.currentMonthYear}');
  debugPrint(
    'View Mode: ${calendarController.isMonthView.value ? "Month" : "Week"}',
  );
  debugPrint('Total Sessions: ${calendarController.sessions.length}');
  debugPrint('Loading: ${calendarController.isLoading.value}');
}

/// Example 6: Navigate calendar
void navigateCalendar() {
  final calendarController = Get.find<CalenderController>();

  // Go to next month
  calendarController.nextMonth();

  // Go to previous month
  calendarController.previousMonth();

  // Switch to week view
  calendarController.setViewMode(false);

  // Switch to month view
  calendarController.setViewMode(true);

  // Select a specific date
  calendarController.selectDate(DateTime(2026, 2, 15));
}

/// Example 7: Complete setup in login controller
class LoginControllerExample {
  final storageService = StorageService();

  Future<void> handleLoginSuccess(Map<String, dynamic> loginResponse) async {
    // Extract IDs from login response
    final teamId = loginResponse['user']['teamId'] ?? loginResponse['teamId'];
    final playerId = loginResponse['user']['_id'] ?? loginResponse['playerId'];

    // Save to storage
    await storageService.saveTeamId(teamId);
    await storageService.savePlayerId(playerId);

    // Also save auth token
    final token = loginResponse['token'];
    await storageService.saveAuthToken(token);

    debugPrint('✅ Login successful, IDs saved');

    // Navigate to home/calendar
    // Get.offAllNamed(Routes.home);
  }
}

/// Example 8: API Request Example (what the controller does internally)
void exampleApiRequest() {
  // This is what happens internally when fetchSessions() is called:

  /*
  final queryParams = {
    'teamId': '6911ba5a8a8cdc09a7b98909',
    'playerId': '6912c3b0beb0f2689dc8efe9',
    'view': 'month',
    'year': '2026',
    'month': '1',
    'week': '1',
  };
  
  final response = await apiService.get(
    path: '${Urls.calendarSessions}',
    query: queryParams,
  );
  
  // Full URL will be:
  // ${Urls.calendarSessions}?teamId=6911ba5a8a8cdc09a7b98909&playerId=6912c3b0beb0f2689dc8efe9&view=month&year=2026&month=1&week=1
  */
}

/// Example 9: Testing with hardcoded IDs (for development)
void setupTestData() async {
  final storageService = StorageService();

  // Use the IDs from your Postman request
  await storageService.saveTeamId('6911ba5a8a8cdc09a7b98909');
  await storageService.savePlayerId('6912c3b0beb0f2689dc8efe9');

  debugPrint('✅ Test data configured');

  // Now when you open the calendar, it will use these IDs
}

/// Example 10: Listening to session changes
void listenToSessionChanges() {
  final calendarController = Get.find<CalenderController>();

  // Listen to sessions list changes
  ever(calendarController.sessions, (sessions) {
    debugPrint('Sessions updated! Total: ${sessions.length}');
  });

  // Listen to loading state
  ever(calendarController.isLoading, (isLoading) {
    debugPrint('Loading state: $isLoading');
  });
}
