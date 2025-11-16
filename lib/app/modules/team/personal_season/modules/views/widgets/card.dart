import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import 'map_widgets.dart'; // import your SimpleGymMap here

class FitnessTestCardWithImages extends StatelessWidget {
  final String dateTime;
  final String gymName;
  final Color statusColor;
  final String locationImage;
  final LatLng gymLocation; // map location
  final double mapRadius;
  final double imageWidth;
  final double imageHeight;
  final VoidCallback? onTap;

  const FitnessTestCardWithImages({
    Key? key,
    required this.dateTime,
    required this.gymName,
    this.statusColor = const Color(0xFF4CAF50),
    required this.locationImage,
    required this.gymLocation,
    this.mapRadius = 200,
    this.imageWidth = 135,  // fixed width
    this.imageHeight = 72,  // fixed height
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        margin: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4EC),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: const Color(0xFFFFE5D9),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date and Time
            Text(
              dateTime,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1A1A1A),
              ),
            ),
            SizedBox(height: 12.h),

            // Gym Name with Status Indicator
            Row(
              children: [
                Container(
                  width: 10.w,
                  height: 10.w,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  gymName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),

            // Images Row (both fixed size)
            Row(
              children: [
                // Left-side static image
                SizedBox(
                  width: imageWidth.w,
                  height: imageHeight.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.r),
                    child: Image.asset(
                      locationImage,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),

                // Right-side map
                SizedBox(
                  width: imageWidth.w,
                  height: imageHeight.h,
                  child: SimpleGymMap(
                    gymLocation: gymLocation,
                    radius: mapRadius,
                    borderRadius: 12, // match card style
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
