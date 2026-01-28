import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/services/storage_service/storage_service.dart';
import '../../../../core/urls/urls.dart';
import '../../../../data/models/calendar/EventWeekModel.dart';
import '../models/calendar_session_model.dart';

class WeeklyScheduleController extends GetxController {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  // Observable list of events
  final RxList<EventWeekModel> events = <EventWeekModel>[].obs;

  // Selected event for details
  final Rx<EventWeekModel?> selectedEvent = Rx<EventWeekModel?>(null);

  // Loading state
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadEvents();
  }

  // Load events from API
  Future<void> loadEvents() async {
    isLoading.value = true;

    try {
      final teamId = _storageService.teamId;
      final playerId = _storageService.playerId;

      if (teamId == null) {
        debugPrint('⚠️ Team ID not found');
        isLoading.value = false;
        return;
      }

      // Get current date
      final now = DateTime.now();
      final year = now.year;
      final month = now.month;

      // Calculate week number
      final firstDayOfMonth = DateTime(year, month, 1);
      final daysDifference = now.difference(firstDayOfMonth).inDays;
      final weekNumber = (daysDifference / 7).floor() + 1;

      debugPrint(
        '📅 Loading week events for: Year=$year, Month=$month, Week=$weekNumber',
      );

      // Build query parameters
      final queryParams = {
        'teamId': teamId,
        'view': 'week',
        'year': year.toString(),
        'month': month.toString(),
        'week': weekNumber.toString(),
      };

      if (playerId != null) {
        queryParams['playerId'] = playerId;
      }

      debugPrint('🔗 API Params: $queryParams');

      final response = await _apiService.get<Map<String, dynamic>>(
        path: Urls.calendarSessions,
        query: queryParams,
      );

      if (response != null) {
        debugPrint('📦 API Response received');
        final sessionResponse = CalendarSessionResponse.fromJson(response);

        // Convert CalendarSession to EventWeekModel
        _convertSessionsToEvents(sessionResponse.data);
        debugPrint('✅ Loaded ${events.length} events for the week');
      }
    } catch (e) {
      debugPrint('❌ Error loading week events: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Convert CalendarSession list to EventWeekModel list
  void _convertSessionsToEvents(List<CalendarSession> sessions) {
    final weekEvents = <EventWeekModel>[];
    final daysOfWeek = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    // Get start of week (Sunday)
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday % 7));

    // Initialize all 7 days of the week
    final weekDates = <int, DateTime>{}; // day of month -> DateTime
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final dayName = daysOfWeek[i];
      final formattedDate = '${date.day} ${_getMonthName(date.month)}';

      weekDates[date.day] = date; // Store for matching

      weekEvents.add(EventWeekModel(day: dayName, date: formattedDate));
    }

    // Add sessions to corresponding days
    for (final session in sessions) {
      // Match session date with week dates more accurately
      final sessionDayOfMonth = session.date.day;

      if (weekDates.containsKey(sessionDayOfMonth)) {
        final eventIndex = weekEvents.indexWhere(
          (e) => e.date.contains(sessionDayOfMonth.toString()),
        );

        if (eventIndex != -1) {
          final color = _getSessionColor(session.type);
          final displayType = _formatSessionType(session.type);

          weekEvents[eventIndex] = EventWeekModel(
            day: weekEvents[eventIndex].day,
            date: weekEvents[eventIndex].date,
            eventType: displayType,
            time: _formatTime(session.startTime, session.endTime),
            location: session.locationName ?? session.location ?? 'TBD',
            color: color,
          );
        }
      }
    }

    events.value = weekEvents;
  }

  // Get color for session type
  Color _getSessionColor(String type) {
    switch (type.toLowerCase()) {
      case 'training':
        return Colors.green;
      case 'match':
        return Colors.blue;
      case 'gym':
        return Colors.orange;
      case 'recovery':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  // Format session type display name
  String _formatSessionType(String type) {
    switch (type.toLowerCase()) {
      case 'training':
        return 'Training';
      case 'gym':
        return 'Personal';
      case 'match':
        return 'Match';
      case 'recovery':
        return 'Recovery';
      default:
        return type;
    }
  }

  // Format time range
  String _formatTime(String? startTime, String? endTime) {
    if (startTime == null && endTime == null) return '';
    if (startTime == null) return endTime!;
    if (endTime == null) return startTime;
    return '$startTime - $endTime';
  }

  // Get month name
  String _getMonthName(int month) {
    const months = [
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

  // Handle event tap
  void onEventTap(EventWeekModel event) {
    if (event.eventType != null) {
      selectedEvent.value = event;
      showEventDetails(event);
    }
  }

  // Show event details in bottom sheet
  void showEventDetails(EventWeekModel event) {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with event type indicator
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: event.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  event.eventType ?? '',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Date
            _buildDetailRow(
              Icons.calendar_today,
              '${event.day}, ${event.date}',
            ),
            const SizedBox(height: 12),

            // Time
            if (event.time != null)
              _buildDetailRow(Icons.access_time, event.time!),
            if (event.time != null) const SizedBox(height: 12),

            // Location
            if (event.location != null)
              _buildDetailRow(Icons.location_on, event.location!),

            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Handle edit action
                      Get.back();
                      Get.snackbar(
                        'Edit Event',
                        'Edit functionality will be implemented',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: event.color,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Edit'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 15, color: Colors.grey[800]),
          ),
        ),
      ],
    );
  }

  // Add new event
  void addEvent(EventWeekModel event) {
    events.add(event);
    Get.snackbar(
      'Success',
      'Event added successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Update event
  void updateEvent(int index, EventWeekModel event) {
    if (index >= 0 && index < events.length) {
      events[index] = event;
      Get.snackbar(
        'Success',
        'Event updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blue,
        colorText: Colors.white,
      );
    }
  }

  // Delete event
  void deleteEvent(int index) {
    if (index >= 0 && index < events.length) {
      events.removeAt(index);
      Get.snackbar(
        'Success',
        'Event deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Filter events by type
  List<EventWeekModel> getEventsByType(String type) {
    return events.where((e) => e.eventType == type).toList();
  }

  // Get events count
  int get totalEvents => events.where((e) => e.eventType != null).length;
  int get matchCount => events.where((e) => e.eventType == 'Match').length;
  int get trainingCount =>
      events.where((e) => e.eventType == 'Training').length;
  int get personalCount =>
      events.where((e) => e.eventType == 'Personal').length;
}
