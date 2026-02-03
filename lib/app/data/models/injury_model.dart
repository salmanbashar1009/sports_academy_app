class InjuryResponse {
  final bool success;
  final String message;
  final List<Injury> data;

  InjuryResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory InjuryResponse.fromJson(Map<String, dynamic> json) {
    return InjuryResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => Injury.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class Injury {
  final String id;
  final String injuryName;
  final DateTime date;
  final DateTime returnDate;
  final String? note;
  final String? status; // active, healed, etc.

  Injury({
    required this.id,
    required this.injuryName,
    required this.date,
    required this.returnDate,
    this.note,
    this.status,
  });

  factory Injury.fromJson(Map<String, dynamic> json) {
    final dateStr = json['date'] as String?;
    final returnDateStr = json['returnDate'] as String?;

    DateTime parsedDate = DateTime.now();
    DateTime parsedReturnDate = DateTime.now();

    if (dateStr != null) {
      try {
        parsedDate = DateTime.parse(dateStr);
      } catch (e) {
        // Use current date if parsing fails
      }
    }

    if (returnDateStr != null) {
      try {
        parsedReturnDate = DateTime.parse(returnDateStr);
      } catch (e) {
        // Use current date + 7 days if parsing fails
        parsedReturnDate = DateTime.now().add(const Duration(days: 7));
      }
    }

    return Injury(
      id: json['_id'] ?? '',
      injuryName: json['injuryName'] ?? '',
      date: parsedDate,
      returnDate: parsedReturnDate,
      note: json['note'],
      status: json['status'],
    );
  }

  String get formattedDate {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String get formattedReturnDate {
    return '${returnDate.year}-${returnDate.month.toString().padLeft(2, '0')}-${returnDate.day.toString().padLeft(2, '0')}';
  }

  int get daysUntilReturn {
    return returnDate.difference(DateTime.now()).inDays;
  }

  String get returnStatus {
    final days = daysUntilReturn;
    if (days < 0) return 'Healed';
    if (days == 0) return 'Return today';
    if (days == 1) return 'Tomorrow';
    return 'In $days days';
  }
}
