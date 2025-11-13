import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../data/models/calendar/EventWeekModel.dart';

class WeeklyScheduleController extends GetxController {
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

  // Load events from data source
  void loadEvents() {
    isLoading.value = true;

    // Simulate loading - replace with actual API call
    Future.delayed(const Duration(milliseconds: 500), () {
      events.value = [
        EventWeekModel(
          day: 'Sun',
          date: '15 October',
          eventType: 'Match',
          time: '5:30 PM - 7:00 PM',
          location: 'HomGround',
          color: Colors.blue,
        ),
        EventWeekModel(
          day: 'Mon',
          date: '16 October',
          eventType: 'Training',
          time: '4:30 PM - 6:00 PM',
          location: 'Main Field',
          color: Colors.green,
        ),
        EventWeekModel(day: 'Tue', date: '17 October'),
        EventWeekModel(day: 'Wed', date: '18 October'),
        EventWeekModel(day: 'Thu', date: '19 October'),
        EventWeekModel(day: 'Fri', date: '20 October'),
        EventWeekModel(day: 'Sat', date: '21 October'),
      ];
      isLoading.value = false;
    });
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
            _buildDetailRow(Icons.calendar_today, '${event.day}, ${event.date}'),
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
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[800],
            ),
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
  int get trainingCount => events.where((e) => e.eventType == 'Training').length;
  int get personalCount => events.where((e) => e.eventType == 'Personal').length;
}

