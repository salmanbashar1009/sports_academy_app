// lib/app/modules/calender/calender/models/calendar_session_model.dart

class CalendarSessionResponse {
  final bool success;
  final String message;
  final List<CalendarSession> data;

  CalendarSessionResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory CalendarSessionResponse.fromJson(Map<String, dynamic> json) {
    List<CalendarSession> sessions = [];

    final data = json['data'];

    if (data == null) {
      return CalendarSessionResponse(
        success: json['success'] ?? false,
        message: json['message'] ?? '',
        data: [],
      );
    }

    // Case 1: data is a List
    if (data is List) {
      for (var item in data) {
        if (item is Map<String, dynamic>) {
          // Check if this is the new structure with "date", "sessions", "matches"
          if (item.containsKey('date') &&
              (item.containsKey('sessions') || item.containsKey('matches'))) {
            final dateStr = item['date']?.toString();

            // Process sessions
            if (item['sessions'] is List) {
              final dateSessions = (item['sessions'] as List)
                  .map((s) {
                    if (s is Map<String, dynamic>) {
                      // Inject date if missing
                      if (s['date'] == null &&
                          s['dateTime'] == null &&
                          s['datetime'] == null &&
                          dateStr != null) {
                        s['date'] = dateStr;
                      }
                      return CalendarSession.fromJson(s);
                    }
                    return null;
                  })
                  .whereType<CalendarSession>()
                  .toList();
              sessions.addAll(dateSessions);
            }

            // Process matches
            if (item['matches'] is List) {
              final dateMatches = (item['matches'] as List)
                  .map((m) {
                    if (m is Map<String, dynamic>) {
                      // Inject date if missing
                      if (m['date'] == null &&
                          m['datetime'] == null &&
                          m['dateTime'] == null &&
                          dateStr != null) {
                        m['date'] = dateStr;
                      }
                      // Matches might not have "type" field, so we ensure it's set
                      if (m['type'] == null) {
                        m['type'] = 'match';
                      }
                      return CalendarSession.fromJson(m);
                    }
                    return null;
                  })
                  .whereType<CalendarSession>()
                  .toList();
              sessions.addAll(dateMatches);
            }
          } else {
            // Original list structure
            sessions.add(CalendarSession.fromJson(item));
          }
        }
      }
    }
    // Case 2: data is a Map (organized by date like "2026-01-08": [...])
    else if (data is Map<String, dynamic>) {
      data.forEach((key, value) {
        // Each key is a date string, each value is a list of sessions for that date
        if (value is List) {
          final dateSessions = value
              .map((item) {
                if (item is Map<String, dynamic>) {
                  return CalendarSession.fromJson(item);
                }
                return null;
              })
              .whereType<CalendarSession>()
              .toList();
          sessions.addAll(dateSessions);
        }
      });
    }

    return CalendarSessionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: sessions,
    );
  }
}

class CalendarSession {
  final String id;
  final String type; // 'training', 'gym', 'match', 'recovery'
  final DateTime date;
  final String? startTime;
  final String? endTime;
  final String? location;
  final String? locationName; // Human-readable location name
  final String? notes;
  final List<String>? assignedPlayers;
  final String? teamId;
  final String? playerId;
  final Map<String, dynamic>? additionalData;

  CalendarSession({
    required this.id,
    required this.type,
    required this.date,
    this.startTime,
    this.endTime,
    this.location,
    this.locationName,
    this.notes,
    this.assignedPlayers,
    this.teamId,
    this.playerId,
    this.additionalData,
  });

  factory CalendarSession.fromJson(Map<String, dynamic> json) {
    return CalendarSession(
      id: json['_id'] ?? json['id'] ?? '',
      type: _determineSessionType(json),
      date: _parseDate(json['dateTime'] ?? json['date'] ?? json['datetime']),
      startTime: json['startTime']?.toString(),
      endTime: json['endTime']?.toString(),
      location: json['location']?.toString(),
      locationName: json['locationName']?.toString(),
      notes: json['notes']?.toString(),
      assignedPlayers: (json['assignedPlayers'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      teamId: json['teamId']?.toString(),
      playerId: json['playerId']?.toString(),
      additionalData: json,
    );
  }

  static String _determineSessionType(Map<String, dynamic> json) {
    // Check if there's a type field
    if (json['type'] != null) {
      return json['type'].toString().toLowerCase();
    }

    // Check if there's a sessionType field
    if (json['sessionType'] != null) {
      return json['sessionType'].toString().toLowerCase();
    }

    // Infer from other fields
    if (json['exercises'] != null) return 'gym';
    if (json['opponent'] != null || json['opponentTeamName'] != null) {
      return 'match';
    }
    if (json['intensity'] != null) {
      final intensity = json['intensity'].toString().toLowerCase();
      if (intensity.contains('recovery')) return 'recovery';
      return 'training';
    }

    return 'training'; // default
  }

  static DateTime _parseDate(dynamic dateValue) {
    if (dateValue == null) return DateTime.now();

    if (dateValue is DateTime) return dateValue;

    if (dateValue is String) {
      try {
        return DateTime.parse(dateValue);
      } catch (e) {
        return DateTime.now();
      }
    }

    return DateTime.now();
  }

  // Helper method to get formatted time range
  String get timeRange {
    if (startTime != null && endTime != null) {
      return '$startTime - $endTime';
    }
    return 'Time not specified';
  }

  // Helper method to check if session is on a specific day
  bool isOnDay(int day, int month, int year) {
    return date.day == day && date.month == month && date.year == year;
  }

  // Helper method to get display-friendly location
  String getDisplayLocation() {
    // Prefer locationName if available
    if (locationName != null && locationName!.isNotEmpty) {
      return locationName!;
    }

    // Fall back to location field
    if (location != null && location!.isNotEmpty) {
      // Check if location looks like coordinates
      if (location!.contains('lat:') || location!.contains('lng:')) {
        return 'Location not specified';
      }
      return location!;
    }

    return 'Location not specified';
  }
}
