import 'attendance_model.dart';

class CalendarResponse {
  final bool success;
  final String message;
  final Map<String, List<Session>> data;

  CalendarResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CalendarResponse.fromJson(Map<String, dynamic> json) {
    final dataMap = <String, List<Session>>{};

    if (json['data'] is Map) {
      (json['data'] as Map<String, dynamic>).forEach((date, sessions) {
        dataMap[date] = (sessions as List)
            .map((session) => Session.fromJson(session))
            .toList();
      });
    }

    return CalendarResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: dataMap,
    );
  }

  Map<String, dynamic> toJson() => {
    'success': success,
    'message': message,
    'data': data.map(
      (date, sessions) =>
          MapEntry(date, sessions.map((s) => s.toJson()).toList()),
    ),
  };
}

class Session {
  final String id;
  final DateTime datetime;
  final Location location;
  final String locationName;
  final String note;
  final List<dynamic> media;
  final String type;
  final String title;
  final List<AttendanceModel> attendance;

  Session({
    required this.id,
    required this.datetime,
    required this.location,
    required this.locationName,
    required this.note,
    required this.media,
    required this.type,
    required this.title,
    required this.attendance,
  });

  factory Session.fromJson(Map<String, dynamic> json) {
    return Session(
      id: json['_id'] ?? '',
      datetime: DateTime.parse(json['datetime'] ?? ''),
      location: Location.fromJson(json['location'] ?? {}),
      locationName: json['locationName'] ?? '',
      note: json['note'] ?? '',
      media: json['media'] ?? [],
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      attendance: json['attendance'] != null
          ? (json['attendance'] as List)
                .map((i) => AttendanceModel.fromJson(i))
                .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'datetime': datetime.toIso8601String(),
    'location': location.toJson(),
    'locationName': locationName,
    'note': note,
    'media': media,
    'type': type,
    'title': title,
    'attendance': attendance.map((i) => i.toJson()).toList(),
  };

  String get formattedDate {
    return '${datetime.year}-${datetime.month.toString().padLeft(2, '0')}-${datetime.day.toString().padLeft(2, '0')}';
  }

  String get formattedTime {
    return '${datetime.hour.toString().padLeft(2, '0')}:${datetime.minute.toString().padLeft(2, '0')}';
  }

  String get formattedDateTime {
    return '$formattedDate $formattedTime';
  }

  int get weekOfMonth {
    final day = datetime.day;
    return ((day - 1) ~/ 7) + 1;
  }

  String get weekLabel {
    return 'Week $weekOfMonth';
  }

  @override
  String toString() {
    return 'Session(id: $id, title: $title, datetime: $formattedDateTime, location: $locationName, note: $note, type: $type, week: $weekOfMonth, attendance: ${attendance.length})';
  }
}

class Location {
  final double lat;
  final double lng;

  Location({required this.lat, required this.lng});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: (json['lat'] ?? 0.0).toDouble(),
      lng: (json['lng'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};
}
