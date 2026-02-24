import '../../../modules/calender/calender/models/calendar_session_model.dart';

class EventWeekModel {
  final String day;
  final String date;
  final List<CalendarSession> sessions;

  EventWeekModel({
    required this.day,
    required this.date,
    this.sessions = const [],
  });
}
