import 'dart:ui';

class EventWeekModel {
  final String day;
  final String date;
  final String? eventType;
  final String? time;
  final String? location;
  final Color? color;

  EventWeekModel({
    required this.day,
    required this.date,
    this.eventType,
    this.time,
    this.location,
    this.color,
  });
}
