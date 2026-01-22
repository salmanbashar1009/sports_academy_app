import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../session_form/controllers/session_form_controller.dart';
import '../controllers/training_gym_matchController.dart';
import '../models/calendar_session_model.dart';

class GymCalendar extends StatelessWidget {
  final CalendarSession? session;

  GymCalendar({super.key, this.session});

  final controller = Get.put(EventDetailsController());
  final fileController = Get.put(SessionFormController());

  @override
  Widget build(BuildContext context) {
    // Set gym-specific data from session
    if (session != null) {
      controller.eventTitle.value = 'GYM SESSION';
      controller.eventDate.value = _formatDate(session!.date);
      controller.eventTime.value = session!.timeRange;
      controller.eventLocation.value = session!.getDisplayLocation();
      controller.matchNotes.value = session!.notes ?? 'No notes';
    } else {
      controller.eventTitle.value = 'Morning Gym';
    }

    return SafeArea(
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.eventTitle.value,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2196F3),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${controller.eventDate.value} • ${controller.eventTime.value}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              controller.eventLocation.value,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Content
              Obx(
                () => controller.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Exercises Section
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: double.infinity,
                                  child: Text(
                                    'Exercises',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                if (session?.additionalData?['exercises'] !=
                                        null &&
                                    (session!.additionalData!['exercises']
                                            as List)
                                        .isNotEmpty)
                                  ...(session!.additionalData!['exercises']
                                          as List)
                                      .map((exercise) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 8,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: const Color(
                                                0xFFFFC107,
                                              ).withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: const Color(0xFFFFC107),
                                                width: 1,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.fitness_center,
                                                  color: Color(0xFFFFC107),
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    exercise.toString(),
                                                    style: const TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      })
                                else
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'N/A',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 24),
                              ],
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                'Attendance',
                                textAlign: TextAlign.start,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (session?.additionalData?['attendance'] !=
                                    null &&
                                (session!.additionalData!['attendance'] as List)
                                    .isNotEmpty)
                              ...(session!.additionalData!['attendance']
                                      as List)
                                  .map((attendance) {
                                    final playerName =
                                        attendance['player'] != null
                                        ? '${attendance['player']['firstName'] ?? ''} ${attendance['player']['lastName'] ?? ''}'
                                              .trim()
                                        : attendance['name'] ?? 'Unknown';
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _buildAttendanceItem(
                                        playerName,
                                        _parseAttendanceStatus(
                                          attendance['isAttending'],
                                        ),
                                        attendance['absenceReason'],
                                        _getInitials(playerName),
                                      ),
                                    );
                                  })
                            else
                              ...(controller.attendanceList).map((attendance) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _buildAttendanceItem(
                                    attendance.name,
                                    attendance.status,
                                    attendance.note,
                                    attendance.initials,
                                  ),
                                );
                              }),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: Text(
                                'Session Notes',
                                textAlign: TextAlign.start,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                session?.notes?.isNotEmpty == true
                                    ? session!.notes!
                                    : 'N/A',
                                textAlign: TextAlign.start,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Location Map
                            if (session?.additionalData?['location'] != null)
                              _buildLocationMap(
                                session!.additionalData!['location'],
                              ),
                            const SizedBox(height: 24),
                            // Media Section
                            if (session?.additionalData?['media'] != null &&
                                (session!.additionalData!['media'] as List)
                                    .isNotEmpty)
                              _buildMediaSection(
                                session!.additionalData!['media'] as List,
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Media',
                                      textAlign: TextAlign.start,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        'N/A',
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceItem(
    String name,
    AttendanceStatus status,
    String? note,
    String initials,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getBackgroundColor(status),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE4D6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    note,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
          ),
          _buildStatusIndicator(status),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.attending:
        return const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF4CAF50), size: 18),
            SizedBox(width: 6),
            Text(
              'Attending',
              style: TextStyle(
                color: Color(0xFF4CAF50),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        );
      case AttendanceStatus.notAttending:
        return const Row(
          children: [
            Icon(Icons.cancel, color: Color(0xFFF44336), size: 18),
            SizedBox(width: 6),
            Text(
              'Not attending',
              style: TextStyle(
                color: Color(0xFFF44336),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        );
      case AttendanceStatus.pending:
        return const Row(
          children: [
            Icon(Icons.schedule, color: Color(0xFFFF9800), size: 18),
            SizedBox(width: 6),
            Text(
              'Pending',
              style: TextStyle(
                color: Color(0xFFFF9800),
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        );
    }
  }

  Color _getBackgroundColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.attending:
        return const Color(0xFFE8F5E9);
      case AttendanceStatus.notAttending:
        return const Color(0xFFFFEBEE);
      case AttendanceStatus.pending:
        return const Color(0xFFFFF3E0);
    }
  }

  Widget _buildMediaSection(List<dynamic> mediaList) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Media',
            textAlign: TextAlign.start,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: mediaList.length,
            itemBuilder: (context, index) {
              final media = mediaList[index];
              final mediaUrl = media is String ? media : media['url'] ?? '';

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey[200],
                ),
                child: mediaUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          mediaUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            );
                          },
                        ),
                      )
                    : Center(child: Icon(Icons.image, color: Colors.grey[400])),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLocationMap(dynamic location) {
    double lat = 0.0;
    double lng = 0.0;
    String locationName = 'N/A';

    // Extract lat/lng and name from location object
    if (location is Map<String, dynamic>) {
      lat = (location['lat'] ?? 0.0).toDouble();
      lng = (location['lng'] ?? 0.0).toDouble();
      locationName =
          location['name'] ??
          location['locationName'] ??
          location['address'] ??
          'N/A';
    }

    // Get location name from session if available
    if (session?.locationName != null && session!.locationName!.isNotEmpty) {
      locationName = session!.locationName!;
    } else if (session?.location != null &&
        session!.location!.isNotEmpty &&
        !session!.location!.contains('lat:')) {
      locationName = session!.location!;
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location',
            textAlign: TextAlign.start,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (lat != 0.0 || lng != 0.0)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 200,
                width: double.infinity,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(lat, lng),
                    initialZoom: 15,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://{s}.basemaps.cartocdn.com/positron/{z}/{x}/{y}{r}.png',
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'com.example.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(lat, lng),
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'N/A',
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  locationName,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 5.w),
                Text(
                  lat != 0.0 || lng != 0.0
                      ? 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}'
                      : 'Coordinates: N/A',
                  textAlign: TextAlign.start,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  AttendanceStatus _parseAttendanceStatus(dynamic status) {
    if (status == null) return AttendanceStatus.pending;
    if (status is bool) {
      return status
          ? AttendanceStatus.attending
          : AttendanceStatus.notAttending;
    }
    final statusStr = status.toString().toLowerCase();
    if (statusStr.contains('attending') || statusStr == 'accepted') {
      return AttendanceStatus.attending;
    } else if (statusStr.contains('not') || statusStr == 'declined') {
      return AttendanceStatus.notAttending;
    }
    return AttendanceStatus.pending;
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return (name[0]).toUpperCase();
  }
}
