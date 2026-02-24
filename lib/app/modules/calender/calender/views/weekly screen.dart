import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/calender_controller.dart';
import '../controllers/WeeklyScheduleController.dart';
import '../models/calendar_session_model.dart';
import '../../../../data/models/calendar/EventWeekModel.dart';
import 'widgets/legend_widget.dart';

class WeeklyScheduleScreen extends StatelessWidget {
  const WeeklyScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(WeeklyScheduleController());
    final calendarController = Get.find<CalenderController>();

    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Dynamic Legend
          LegendWidget(
            sessionTypes: calendarController.getActiveSessionTypes(),
          ),
          const SizedBox(height: 24),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                controller.weekRangeText,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              Text(
                'Tap an event for details',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Event Cards Grouped by Day
          controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.events.length,
                  itemBuilder: (context, index) {
                    final dayEvents = controller.events[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: DayEventTile(
                        dayEvents: dayEvents,
                        onSessionTap: controller.onEventTap,
                        controller: controller,
                      ),
                    );
                  },
                ),

          SizedBox(height: 70.h),
        ],
      ),
    );
  }
}

class DayEventTile extends StatelessWidget {
  final EventWeekModel dayEvents;
  final Function(CalendarSession) onSessionTap;
  final WeeklyScheduleController controller;

  const DayEventTile({
    super.key,
    required this.dayEvents,
    required this.onSessionTap,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    bool hasMultiple = dayEvents.sessions.length > 1;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: dayEvents.sessions.isEmpty
            ? _buildSimpleTile('No events', null, null, null)
            : hasMultiple
            ? ExpansionTile(
                title: _buildTileHeader(
                  '${dayEvents.sessions.length} Events',
                  null,
                  null,
                ),
                children: dayEvents.sessions.map((session) {
                  return ListTile(
                    onTap: () => onSessionTap(session),
                    leading: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: controller.getSessionColor(session.type),
                        shape: BoxShape.circle,
                      ),
                    ),
                    title: Text(
                      controller.formatSessionType(session.type),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      session.locationName ?? session.location ?? 'TBD',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    trailing: Text(
                      session.timeRange,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              )
            : _buildSimpleTile(
                controller.formatSessionType(dayEvents.sessions.first.type),
                dayEvents.sessions.first.timeRange,
                dayEvents.sessions.first.locationName ??
                    dayEvents.sessions.first.location,
                () => onSessionTap(dayEvents.sessions.first),
                color: controller.getSessionColor(
                  dayEvents.sessions.first.type,
                ),
              ),
      ),
    );
  }

  Widget _buildSimpleTile(
    String title,
    String? time,
    String? location,
    VoidCallback? onTap, {
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildTileHeader(title, time, location, color: color),
      ),
    );
  }

  Widget _buildTileHeader(
    String title,
    String? time,
    String? location, {
    Color? color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left - Date
        SizedBox(
          width: 60,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dayEvents.day,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dayEvents.date.split(' ').first, // Just the day number
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),

        // Middle - Session Info
        Expanded(
          child: Row(
            children: [
              if (color != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: title == 'No events'
                      ? Colors.grey[400]
                      : Colors.black87,
                ),
              ),
            ],
          ),
        ),

        // Right - Time/Location
        if (time != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (location != null)
                Text(
                  location.length > 15
                      ? '${location.substring(0, 12)}...'
                      : location,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                ),
            ],
          ),
      ],
    );
  }
}
