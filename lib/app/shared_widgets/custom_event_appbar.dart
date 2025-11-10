// ignore_for_file: deprecated_member_use, use_super_parameters

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class CustomEventAppbar extends PreferredSize {
  final VoidCallback onBackPressed;
  final String title;
  final bool showCheckmark;
  final String category;
  final String matchType;
  final String status;
  final DateTime dateTime;
  final String location;
  final Color primaryColor;
  final Color textColor;
  final Color subtleColor;

  CustomEventAppbar({
    Key? key,
    required this.onBackPressed,
    required this.title,
    this.showCheckmark = false,
    required this.category,
    required this.matchType,
    required this.status,
    required this.dateTime,
    required this.location,
    this.primaryColor = const Color(0xFF0891B2),
    this.textColor = const Color(0xFF1F2937),
    this.subtleColor = const Color(0xFF6B7280),
  }) : super(
         key: key,
         preferredSize: Size.fromHeight(
           (150 +
                   ((((title.length + 29) ~/ 30) - 1) * 20).clamp(0, 100) +
                   ((((location.length + 29) ~/ 30) - 1) * 16).clamp(0, 80))
               .toDouble(),
         ),
         child: SafeArea(
           child: Material(
             elevation: 2,
             child: Container(
               color: Colors.white,
               padding: const EdgeInsets.symmetric(
                 horizontal: 16,
                 vertical: 12,
               ),
               child: Row(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   GestureDetector(
                     onTap: onBackPressed,
                     child: Icon(Icons.arrow_back, color: textColor, size: 24),
                   ),
                   const SizedBox(width: 12),
                   Expanded(
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Row(
                           children: [
                             Icon(
                               Icons.sports_soccer,
                               size: 20,
                               color: primaryColor,
                             ),
                             const SizedBox(width: 8),
                             Text(
                               '${showCheckmark ? '' : ''}$title',
                               style: TextStyle(
                                 fontSize: 22,
                                 fontWeight: FontWeight.w600,
                                 color: textColor,
                               ),
                             ),
                           ],
                         ),
                         const SizedBox(height: 8),
                         Row(
                           children: [
                             Text(
                               category,
                               style: TextStyle(
                                 fontSize: 14,
                                 color: subtleColor,
                               ),
                             ),
                             const SizedBox(width: 8),
                             Text('•', style: TextStyle(color: subtleColor)),
                             const SizedBox(width: 8),
                             Text(
                               matchType,
                               style: TextStyle(
                                 fontSize: 14,
                                 color: subtleColor,
                               ),
                             ),
                             const SizedBox(width: 12),
                             Container(
                               padding: const EdgeInsets.symmetric(
                                 horizontal: 8,
                                 vertical: 4,
                               ),
                               decoration: BoxDecoration(
                                 color: primaryColor.withOpacity(0.15),
                                 borderRadius: BorderRadius.circular(12),
                               ),
                               child: Text(
                                 status,
                                 style: TextStyle(
                                   fontSize: 12,
                                   fontWeight: FontWeight.w500,
                                   color: primaryColor,
                                 ),
                               ),
                             ),
                           ],
                         ),
                         const SizedBox(height: 12),
                         Row(
                           children: [
                             Icon(
                               Icons.calendar_today,
                               size: 16,
                               color: subtleColor,
                             ),
                             const SizedBox(width: 8),
                             Text(
                               _formatDateTime(dateTime),
                               style: TextStyle(fontSize: 14, color: textColor),
                             ),
                           ],
                         ),
                         const SizedBox(height: 8),
                         Row(
                           children: [
                             Icon(
                               Icons.location_on,
                               size: 16,
                               color: subtleColor,
                             ),
                             const SizedBox(width: 8),
                             Expanded(
                               child: Text(
                                 location,
                                 style: TextStyle(
                                   fontSize: 14,
                                   color: textColor,
                                 ),
                               ),
                             ),
                           ],
                         ),
                       ],
                     ),
                   ),
                 ],
               ),
             ),
           ),
         ),
       );

  static String _formatDateTime(DateTime dateTime) {
    final formatter = DateFormat('EEEE, MMMM d, yyyy \'at\' HH:mm');
    return formatter.format(dateTime);
  }
}
