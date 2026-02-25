import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/storage_service/storage_service.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../../../../routes/app_pages.dart';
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
    // Setup watchers
    ever(sessions, (_) => _updateCalendarDays());
    ever(currentDate, (_) => _updateCalendarDays());
    // Load user data and fetch sessions
    _loadUserData();
  }

  // Load user data from storage
  void _loadUserData() {
    teamId.value = _storageService.teamId;
    playerId.value = _storageService.playerId;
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

      final queryParams = <String, String>{
        'view': isMonthView.value ? 'month' : 'week',
        'year': currentDate.value.year.toString(),
      };

      if (isMonthView.value) {
        queryParams['month'] = currentDate.value.month.toString();
        queryParams['value'] = currentDate.value.month.toString();
      } else {
        final weekOfYear = _getWeekOfYear(currentDate.value);
        queryParams['value'] = weekOfYear.toString();
        debugPrint('📅 Week of year decided: $weekOfYear');
      }

      if (player != null) queryParams['playerId'] = player;

      debugPrint('📅 Fetching calendar sessions with params: $queryParams');

      final String path;
      if (_storageService.isStaff) {
        path = Urls.getTeamCalendar(team);
      } else {
        path = Urls.calendarSessions;
        queryParams['teamId'] = team;
      }

      final response = await _apiService.get<Map<String, dynamic>>(
        path: path,
        query: queryParams,
      );

      if (response == null) {
        debugPrint('⚠️ calendar sessions response was null');
        sessions.clear();
        return;
      }

      final parsed = CalendarSessionResponse.fromJson(response);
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

  int _getWeekOfYear(DateTime date) {
    // Week starts on Sunday. Week 1 contains January 1st.
    DateTime firstDayOfYear = DateTime(date.year, 1, 1);
    int firstSundayOffset = (7 - (firstDayOfYear.weekday % 7)) % 7;
    DateTime firstSunday = firstDayOfYear.add(
      Duration(days: firstSundayOffset),
    );

    if (date.isBefore(firstSunday)) {
      return 1;
    }

    int daysSinceFirstSunday = date.difference(firstSunday).inDays;
    return (daysSinceFirstSunday / 7).floor() + 2;
  }

  void viewSession(CalendarSession session) {
    if (session.id.isEmpty) {
      debugPrint('[Calender] ❌ ERROR: Session ID is empty!');
      Get.snackbar(
        'Error',
        'Session ID is empty. Cannot load session details.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
      );
      return;
    }

    final now = DateTime.now();
    final isCompleted = session.date.isBefore(now);

    if (session.type.toLowerCase() == 'match') {
      if (isCompleted) {
        debugPrint('[Calender] Navigating to COMPLETED_MATCH: ${session.id}');
        Get.toNamed(Routes.COMPLETED_MATCH, arguments: {'matchId': session.id});
      } else {
        debugPrint(
          '[Calender] Navigating to UPCOMING_MATCH_VIEW: ${session.id}',
        );
        Get.toNamed(
          Routes.UPCOMING_MATCH_VIEW,
          arguments: {'matchId': session.id},
        );
      }
    } else {
      debugPrint('[Calender] Navigating to session details: ${session.id}');
      Get.toNamed(
        Routes.sessionDetails,
        arguments: {'sessionId': session.id, 'sessionType': session.type},
      );
    }
  }

  Future<List<CalendarSession>> _filterSessionsForRole(
    List<CalendarSession> all,
  ) async {
    final role = _storageService.userRole.toLowerCase();

    if (_storageService.isStaff) {
      return all;
    }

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

    if (role == 'parent') {
      final pid = playerId.value ?? _storageService.playerId;
      if (pid != null) {
        return all.where((s) {
          if (s.playerId != null && s.playerId == pid) return true;
          if (s.assignedPlayers != null && s.assignedPlayers!.contains(pid)) {
            return true;
          }
          return false;
        }).toList();
      }

      try {
        final resp = await _apiService.get<Map<String, dynamic>>(
          path: Urls.getChildren(),
        );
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

    return all;
  }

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
  }

  bool _hasSessionOnDay(int day, String type) {
    return sessions.any(
      (session) =>
          session.type.toLowerCase() == type.toLowerCase() &&
          session.isOnDay(day, currentDate.value.month, currentDate.value.year),
    );
  }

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

  List<CalendarSession> getSelectedDateSessions() {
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
    return sessions
        .where(
          (session) =>
              session.date.month == currentDate.value.month &&
              session.date.year == currentDate.value.year,
        )
        .toList();
  }

  Map<String, Color> getActiveSessionTypes() {
    const sessionTypeColors = {
      'training': Color(0xFF2F7FA6),
      'match': Color(0xFF2F7FA6),
      'gym': Color(0xFF2F7FA6),
      'recovery': Color(0xFF2F7FA6),
    };

    final activeTypes = <String, Color>{};
    final monthSessions = sessions.where(
      (session) =>
          session.date.month == currentDate.value.month &&
          session.date.year == currentDate.value.year,
    );

    for (final session in monthSessions) {
      final type = session.type.toLowerCase();
      if (sessionTypeColors.containsKey(type)) {
        activeTypes[_capitalize(type)] = sessionTypeColors[type]!;
      }
    }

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

  String _capitalize(String s) =>
      s.isEmpty ? '' : s[0].toUpperCase() + s.substring(1);

  void setViewMode(bool isMonth) {
    isMonthView.value = isMonth;
    fetchSessions();
  }

  void previousMonth() {
    if (isMonthView.value) {
      currentDate.value = DateTime(
        currentDate.value.year,
        currentDate.value.month - 1,
      );
    } else {
      currentDate.value = currentDate.value.subtract(const Duration(days: 7));
    }
    fetchSessions();
  }

  void nextMonth() {
    if (isMonthView.value) {
      currentDate.value = DateTime(
        currentDate.value.year,
        currentDate.value.month + 1,
      );
    } else {
      currentDate.value = currentDate.value.add(const Duration(days: 7));
    }
    fetchSessions();
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
    isDateSelected.value = true;
  }

  void clearDateSelection() {
    selectedDate.value = null;
    isDateSelected.value = false;
  }

  bool isToday(int day) {
    final today = DateTime.now();
    return currentDate.value.year == today.year &&
        currentDate.value.month == today.month &&
        day == today.day;
  }

  void setPlayerId(String id) {
    playerId.value = id;
    fetchSessions();
  }

  void setTeamId(String id) {
    teamId.value = id;
    fetchSessions();
  }
}
