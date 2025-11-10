import 'package:flutter/material.dart';

class WeekdayLabelsWidget extends StatelessWidget {
  const WeekdayLabelsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: weekdays
          .map((day) => SizedBox(
        width: 40,
        child: Text(
          day,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
      ))
          .toList(),
    );
  }
}