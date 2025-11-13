import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendanceStatusWidget extends StatelessWidget {
  final int attendingCount;
  final int notAttendingCount;
  final int pendingCount;

  const AttendanceStatusWidget({
    super.key,
    required this.attendingCount,
    required this.notAttendingCount,
    required this.pendingCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.h, vertical: 24.h),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFF9F5), Color(0xFFFFE5D9).withAlpha(78)],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildStatusItem(context:  context, label:  'Attending',count:  attendingCount),
          SizedBox(height: 12.h),
          _buildStatusItem(context: context, label:  'Not attending',count:  notAttendingCount),
           SizedBox(height: 12.h),
          _buildStatusItem(context: context,label:  'Pending',count:  pendingCount),
        ],
      ),
    );
  }

  Widget _buildStatusItem({required BuildContext context, required String label,required int count}) {
    return Container(
      height: 40.h,
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD6A7),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}