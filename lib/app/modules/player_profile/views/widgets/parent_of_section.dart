import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ParentOfSection extends StatelessWidget {
  final List<dynamic> children;

  const ParentOfSection({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Parent Of',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        SizedBox(height: 12.h),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: children.length,
          itemBuilder: (context, index) {
            return _buildChildItem(children[index]);
          },
        ),
        SizedBox(height: 24.h),
      ],
    );
  }

  Widget _buildChildItem(dynamic child) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.blue.shade300),
        borderRadius: BorderRadius.circular(8.r),
        color: Colors.blue.shade50,
      ),
      child: Row(
        children: [
          Icon(Icons.person_outline, color: Colors.blue.shade700, size: 18.r),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              child.toString(),
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.blue.shade900,
                fontWeight: FontWeight.w500,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
