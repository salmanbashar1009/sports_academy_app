import 'dart:ui';

class UpcomingSession {
  final String id;
  final String type;
  final String? repeatInfo;
  final DateTime dateTime;
  final String location;
  final String? intensity;
  final String? opponent;
  final String? competition;
  final String description;
  final Color typeColor;

  UpcomingSession({
    required this.id,
    required this.type,
    this.repeatInfo,
    required this.dateTime,
    required this.location,
    this.intensity,
    this.opponent,
    this.competition,
    required this.description,
    required this.typeColor,
  });
}