import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SingleCounter extends StatelessWidget {
  final int value;
  final Function(int) onChanged;

  const SingleCounter({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 2.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
          Column(
            children: [
              GestureDetector(
                onTap: () => onChanged(value + 1),
                child: Icon(Icons.arrow_drop_up, color: Colors.grey),
              ),
              GestureDetector(
                onTap: () => onChanged(value > 0 ? value - 1 : 0),
                child: Icon(Icons.arrow_drop_down, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}