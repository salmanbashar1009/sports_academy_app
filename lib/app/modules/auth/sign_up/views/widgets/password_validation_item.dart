import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ValidationItem extends StatelessWidget {
  final String text;
  final bool isValid;

  const ValidationItem({super.key,
    required this.text,
    required this.isValid,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.check_box,
            color: isValid ? Colors.green : Color(0xFF212529).withAlpha(150)),
        SizedBox(width: 12.h),
        Expanded(
          child: Text(
            text,
            style: Theme
                .of(context)
                .textTheme
                .bodySmall
                ?.copyWith(
                color: Color(0xFF212529).withAlpha(150)
            ),
          ),
        ),
      ],
    );
  }
}