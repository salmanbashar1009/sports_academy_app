import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'counter_field.dart';

class DoubleCounter extends StatelessWidget {
  final String label1;
  final int value1;
  final Function(int) onChanged1;
  final String label2;
  final int value2;
  final Function(int) onChanged2;

  const DoubleCounter({
    super.key,
    required this.label1,
    required this.value1,
    required this.onChanged1,
    required this.label2,
    required this.value2,
    required this.onChanged2,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 5.h),
        Row(
          children: [
            Expanded(
              child: CounterField(
                label: label1,
                value: value1,
                onChanged: onChanged1,
              ),
            ),
            SizedBox(width: 16),
            Expanded(
              child: CounterField(
                label: label2,
                value: value2,
                onChanged: onChanged2,
              ),
            ),
          ],
        ),
      ],
    );
  }
}