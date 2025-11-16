import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const StatsSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Divider(
          thickness: 1,
          color: Colors.black.withAlpha(26),  // Right padding
        ),
        SizedBox(height: 5.h),
        ...children,
      ],
    );
  }
}