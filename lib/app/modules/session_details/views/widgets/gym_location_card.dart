import 'package:bikelog_strive_app/app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

class GymLocationCard extends StatelessWidget {
  const GymLocationCard({super.key});

  // Twin Peaks, San Francisco
  static const LatLng gymLocation = LatLng(37.755, -122.447);
  static const double initialZoom = 15.5;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.map_outlined, size: 20.r, color: AppColors.greyColor),
            SizedBox(width: 10.w),
            Text(
              'GYM Location',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
              ),
            ),
            Spacer(),
            Transform.rotate(
                angle: 90 * 3.14 / 180,
                child: _IconButton(icon: Icons.cable_outlined)),

          ],
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: Color(0xFFFFD6A7).withAlpha(128)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFF9F5), Color(0xFFFFE5D9).withAlpha(78)],
            ),
          ),
          child: ClipRRect(
            //borderRadius:
            // const BorderRadius.vertical(bottom: Radius.circular(20)),
            child: SizedBox(
              height: 180,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: gymLocation,
                  initialZoom: initialZoom,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.gym.app',
                    maxZoom: 20,
                    // Optional: show a placeholder when a tile fails to load
                    errorImage: const AssetImage('assets/fallback_tile.png'),
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: gymLocation,
                        width: 36.w,
                        height: 36.h,
                        child: const _GymPin(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Small reusable button
class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Icon(icon, size: 20.r, color: AppColors.greyColor);
  }
}

// Red pin with shadow
class _GymPin extends StatelessWidget {
  const _GymPin();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Icon(Icons.location_on, color: Colors.red, size: 30.r),
    );
  }
}
