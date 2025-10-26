import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Session {
  final String type;
  final String dateTime;
  final String location;
  final String coach;
  final String? opponent;

  Session({
    required this.type,
    required this.dateTime,
    required this.location,
    required this.coach,
    this.opponent,
  });

  // String get formattedTime {
  //   final timeOfDay = TimeOfDay.fromDateTime(dateTime);
  //   final hour = timeOfDay.hourOfPeriod == 0 ? 12 : timeOfDay.hourOfPeriod;
  //   final minute = timeOfDay.minute.toString().padLeft(2, '0');
  //   final period = timeOfDay.period == DayPeriod.am ? 'AM' : 'PM';
  //   return "$hour:$minute $period";
  // }
  //
  //
  // String get formattedDate => DateFormat('d MMM yyyy').format(dateTime);
}

enum SessionType { training, match, personal }


