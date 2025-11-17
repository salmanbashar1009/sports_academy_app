import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class SimpleGymMap extends StatelessWidget {
  final LatLng gymLocation;
  final double radius;
  final double borderRadius; // new parameter

  const SimpleGymMap({
    super.key,
    required this.gymLocation,
    this.radius = 200,
    this.borderRadius = 16.0, // default border radius
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: gymLocation,
            initialZoom: 15.5,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.gym.app',
            ),
            CircleLayer(
              circles: [
                CircleMarker(
                  point: gymLocation,
                  color: Colors.blue.withOpacity(0.2),
                  borderStrokeWidth: 2.0,
                  borderColor: Colors.blue,
                  radius: radius,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: gymLocation,
                  width: 36,
                  height: 36,
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 36,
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
