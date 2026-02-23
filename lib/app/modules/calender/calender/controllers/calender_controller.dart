import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/storage_service/storage_service.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../models/calendar_session_model.dart';

class CalenderController extends GetxController {
  final StorageService _storageService = StorageService();
  final ApiService _apiService = ApiService();

  // Observable variables
  final isMonthView = true.obs;
  final currentDate = DateTime.now().obs;
  final selectedDate = Rx<DateTime?>(
    null,
  ); // Track selected date for displaying sessions
  final isDateSelected =
      false.obs; // Track if user has selected a specific date
  final isLoading = false.obs;
  final sessions = <CalendarSession>[].obs;
  final calendarDays = <Map<String, dynamic>>[].obs;

  // User data
  final teamId = RxnString();
  final playerId = RxnString();

  @override
  void onInit() {
    super.onInit();
    // Initialize selected date to today
    selectedDate.value = DateTime.now();
    // Don't initialize calendar days yet - wait for sessions to load
    // Setup watchers
    ever(sessions, (_) => _updateCalendarDays());
    ever(currentDate, (_) => _updateCalendarDays());
    // Load user data and fetch sessions
    _loadUserData();
  }

  // Load user data from storage
  void _loadUserData() {
    teamId.value = _storageService.teamId;
    // You might need to add playerId to storage service
    // For now, we'll fetch it when needed
    fetchSessions();
  }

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
      'December',
    ];
    return '${months[currentDate.value.month - 1]} ${currentDate.value.year}';
  }

  // Get current week number
  int get currentWeekNumber {
    final firstDayOfMonth = DateTime(
      currentDate.value.year,
      currentDate.value.month,
      1,
    );
    final daysDifference = currentDate.value.difference(firstDayOfMonth).inDays;
    return (daysDifference / 7).floor() + 1;
  }

  // Fetch sessions from API
  Future<void> fetchSessions() async {
    try {
      isLoading.value = true;

      final team = teamId.value ?? _storageService.teamId;
      final player = playerId.value ?? _storageService.playerId;

      if (team == null) {
        debugPrint('⚠️ fetchSessions() skipped: teamId is null');
        sessions.clear();
        return;
      }

      // Build query params similar to other controllers
      final year = currentDate.value.year;
      final month = currentDate.value.month;
      final firstDayOfMonth = DateTime(year, month, 1);
      final daysDifference = currentDate.value
          .difference(firstDayOfMonth)
          .inDays;
      final week = (daysDifference / 7).floor() + 1;

      final queryParams = <String, String>{
        'teamId': team,
        'view': isMonthView.value ? 'month' : 'week',
        'year': year.toString(),
        'month': month.toString(),
        'week': week.toString(),
      };

      if (player != null) queryParams['playerId'] = player;

      debugPrint('📅 Fetching calendar sessions with params: $queryParams');

      final response = await _apiService.get<Map<String, dynamic>>(
        path: Urls.calendarSessions,
        query: queryParams,
      );

      if (response == null) {
        debugPrint('⚠️ calendar sessions response was null');
        sessions.clear();
        return;
      }

      // Parse response into CalendarSession objects
      final parsed = CalendarSessionResponse.fromJson(response);

      // Filter sessions according to user role
      final filtered = await _filterSessionsForRole(parsed.data);

      sessions.value = filtered;
      debugPrint('✅ Loaded ${sessions.length} calendar sessions (filtered)');
    } catch (e) {
      debugPrint('❌ Error in fetchSessions(): $e');
      sessions.clear();
    } finally {
      isLoading.value = false;
    }
  }

  // Filter sessions based on the stored user role
  Future<List<CalendarSession>> _filterSessionsForRole(
    List<CalendarSession> all,
  ) async {
    final role = _storageService.userRole.toLowerCase();

    // Coach / admin: show all team sessions
    if (role == 'coach' || role == 'admin' || role == 'manager') {
      return all;
    }

    // Player: filter sessions by playerId or assignedPlayers
    if (role == 'player') {
      final pid = playerId.value ?? _storageService.playerId;
      if (pid == null) return [];
      return all.where((s) {
        if (s.playerId != null && s.playerId == pid) return true;
        if (s.assignedPlayers != null && s.assignedPlayers!.contains(pid)) {
          return true;
        }
        return false;
      }).toList();
    }

    // Parent: try to use stored playerId(s) or fetch children
    if (role == 'parent') {
      // Check if a playerId was provided in storage
      final pid = playerId.value ?? _storage_service_getPlayerId();
      if (pid != null) {
        return all.where((s) {
          if (s.playerId != null && s.playerId == pid) return true;
          if (s.assignedPlayers != null && s.assignedPlayers!.contains(pid)) {
            return true;
          }
          return false;
        }).toList();
      }

      // Otherwise fetch children from API and filter by their IDs
      try {
        final resp = await _api_service_getChildrenSafe();
        if (resp == null) return [];
        final childIds = <String>[];
        final data = resp['data'];
        if (data is List) {
          for (final item in data) {
            if (item is Map<String, dynamic>) {
              final id = item['_id'] ?? item['id'];
              if (id != null) childIds.add(id.toString());
            }
          }
        }

        if (childIds.isEmpty) return [];

        return all.where((s) {
          if (s.playerId != null && childIds.contains(s.playerId)) return true;
          if (s.assignedPlayers != null &&
              s.assignedPlayers!.any((p) => childIds.contains(p))) {
            return true;
          }
          return false;
        }).toList();
      } catch (_) {
        return [];
      }
    }

    // Default fallback: show team sessions
    return all;
  }

  String? _storage_service_getPlayerId() {
    return _storageService.playerId;
  }

  // Safe wrapper to call ApiService.getChildren without throwing
  Future<Map<String, dynamic>?> _api_service_getChildrenSafe() async {
    try {
      return await _api_service_getChildren();
    } catch (e) {
      debugPrint('❌ Failed to fetch children: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> _api_service_getChildren() async {
    return await _apiService.get<Map<String, dynamic>>(
      path: Urls.getChildren(),
    );
  }

  // Generate calendar days for the current month
  void _updateCalendarDays() {
    final firstDayOfMonth = DateTime(
      currentDate.value.year,
      currentDate.value.month,
      1,
    );
    final lastDayOfMonth = DateTime(
      currentDate.value.year,
      currentDate.value.month + 1,
      0,
    );
    final startingWeekday = firstDayOfMonth.weekday % 7;

    final days = <Map<String, dynamic>>[];

    // Previous month days to fill the first week
    final prevMonthDays = DateTime(
      currentDate.value.year,
      currentDate.value.month,
      0,
    ).day;
    for (int i = startingWeekday - 1; i >= 0; i--) {
      days.add({
        'day': prevMonthDays - i,
        'isCurrentMonth': false,
        'hasTraining': false,
        'hasGym': false,
        'hasMatch': false,
        'hasRecovery': false,
      });
    }

    // Current month days with events
    for (int i = 1; i <= lastDayOfMonth.day; i++) {
      days.add({
        'day': i,
        'isCurrentMonth': true,
        'hasTraining': _hasSessionOnDay(i, 'training'),
        'hasGym': _hasSessionOnDay(i, 'gym'),
        'hasMatch': _hasSessionOnDay(i, 'match'),
        'hasRecovery': _hasSessionOnDay(i, 'recovery'),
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
        'hasRecovery': false,
      });
    }

    calendarDays.value = days;
    debugPrint('📅 Calendar days updated: ${days.length} days');
  }

  // Check if a specific day has a session of a specific type
  bool _hasSessionOnDay(int day, String type) {
    return sessions.any(
      (session) =>
          session.type.toLowerCase() == type.toLowerCase() &&
          session.isOnDay(day, currentDate.value.month, currentDate.value.year),
    );
  }

  // Get sessions for a specific day
  List<CalendarSession> getSessionsForDay(int day) {
    return sessions
        .where(
          (session) => session.isOnDay(
            day,
            currentDate.value.month,
            currentDate.value.year,
          ),
        )
        .toList();
  }

  // Get sessions for the selected date or all current month sessions
  List<CalendarSession> getSelectedDateSessions() {
    // If a specific date is selected, return sessions for that date only
    if (isDateSelected.value && selectedDate.value != null) {
      return sessions
          .where(
            (session) => session.isOnDay(
              selectedDate.value!.day,
              selectedDate.value!.month,
              selectedDate.value!.year,
            ),
          )
          .toList();
    }

    // Otherwise, return all sessions for the current month
    return sessions
        .where(
          (session) =>
              session.date.month == currentDate.value.month &&
              session.date.year == currentDate.value.year,
        )
        .toList();
  }

  // Get events for a specific day (formatted for UI)
  List<Map<String, dynamic>> getEventsForDay(int day) {
    final daySessions = getSessionsForDay(day);
    return daySessions.map((session) {
      return {
        'type': session.type,
        'title': _formatSessionTitle(session.type),
        'time': session.timeRange,
        'location': session.location ?? 'Location not specified',
        'session': session,
      };
    }).toList();
  }

  String _formatSessionTitle(String type) {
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
        return type;
    }
  }

  /// Get active session types for the current month with their colors
  /// Only includes session types that have at least one session in the current period
  Map<String, Color> getActiveSessionTypes() {
    const sessionTypeColors = {
      'training': Color(0xFF4CAF50),
      'match': Color(0xFF2196F3),
      'gym': Color(0xFFFFC107),
      'recovery': Color(0xFF9C27B0),
    };

    final activeTypes = <String, Color>{};

    // Get all sessions for current month
    final monthSessions = sessions.where(
      (session) =>
          session.date.month == currentDate.value.month &&
          session.date.year == currentDate.value.year,
    );

    // Check which types have sessions
    for (final session in monthSessions) {
      final type = session.type.toLowerCase();
      if (sessionTypeColors.containsKey(type) &&
          !activeTypes.containsKey(_formatSessionTitle(type))) {
        activeTypes[_formatSessionTitle(type)] = sessionTypeColors[type]!;
      }
    }

    // If no sessions found, return all types as default
    if (activeTypes.isEmpty) {
      return {
        'Training': sessionTypeColors['training']!,
        'Match': sessionTypeColors['match']!,
        'Gym': sessionTypeColors['gym']!,
        'Recovery': sessionTypeColors['recovery']!,
      };
    }

    return activeTypes;
  }

  // Toggle between month and week view
  void setViewMode(bool isMonth) {
    isMonthView.value = isMonth;
    fetchSessions(); // Refetch when view changes
  }

  // Navigate to previous month
  void previousMonth() {
    currentDate.value = DateTime(
      currentDate.value.year,
      currentDate.value.month - 1,
    );
    fetchSessions();
  }

  // Navigate to next month
  void nextMonth() {
    currentDate.value = DateTime(
      currentDate.value.year,
      currentDate.value.month + 1,
    );
    fetchSessions();
  }

  // Select a specific date
  void selectDate(DateTime date) {
    selectedDate.value = date;
    isDateSelected.value = true;
    debugPrint(
      '📍 Selected date: ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    );
  }

  // Clear date selection (show all sessions)
  void clearDateSelection() {
    selectedDate.value = null;
    isDateSelected.value = false;
    debugPrint('🔄 Cleared date selection - showing all sessions');
  }

  // Check if a date is today
  bool isToday(int day) {
    final today = DateTime.now();
    return currentDate.value.year == today.year &&
        currentDate.value.month == today.month &&
        day == today.day;
  }

  // Set player ID (call this when you have the player ID)
  void setPlayerId(String id) {
    playerId.value = id;
    fetchSessions();
  }

  // Set team ID (call this when you have the team ID)
  void setTeamId(String id) {
    teamId.value = id;
    fetchSessions();
  }

  @override
  void onClose() {
    // Clean up resources if needed
    super.onClose();
  }
}
