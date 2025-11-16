import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FitnessTestCarda extends StatelessWidget {
  final String? profileImage;
  final String title;
  final String date;
  final String time;
  final String statusLabel;
  final Color? statusColor;
  final VoidCallback? onTap;
  final String? backgroundImage;

  const FitnessTestCarda({
    Key? key,
    this.profileImage,
    required this.title,
    required this.date,
    required this.time,
    required this.statusLabel,
    this.statusColor,
    this.onTap,
    this.backgroundImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4EC),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFFFE5D9),
            width: 1,
          ),
          image: backgroundImage != null
              ? DecorationImage(
            image: AssetImage(backgroundImage!),
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            opacity: 0.15,
          )
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Circular Profile Image
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFFFFFFFF),
                  width: 4,
                ),
                image: profileImage != null
                    ? DecorationImage(
                  image: AssetImage(profileImage!),
                  fit: BoxFit.cover,
                )
                    : null,
              ),
              child: profileImage == null
                  ? Icon(
                Icons.person,
                size: 24.w,
                color: const Color(0xFFFF8A50),
              )
                  : null,
            ),

            SizedBox(width: 12.w),

            // Middle text contents
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A1A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: 4.h),

                  // Date + Status Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left side → Date
                      Flexible(
                        child: Text(
                          date,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF666666),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      SizedBox(width: 8.w),

                      // Right side → Circle + Status text
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: BoxDecoration(
                              color: statusColor ?? const Color(0xFF4CAF50),
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: statusColor ?? const Color(0xFF4CAF50),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  SizedBox(height: 4.h),

                  // Time text
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF666666),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}