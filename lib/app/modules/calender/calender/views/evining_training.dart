import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared_widgets/file_picker_conteiner.dart';
import '../controllers/training_gym_matchController.dart';
import '../models/calendar_session_model.dart';

class EventDetailsModal extends StatelessWidget {
  final CalendarSession? session;

  EventDetailsModal({super.key, this.session});

  final controller = Get.put(EventDetailsController());

  @override
  Widget build(BuildContext context) {
    // Initialize controller with session data
    if (session != null) {
      controller.initializeWithSession(session!);
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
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
                      child: Obx(() => Column(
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
                      )),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Scrollable content
              Expanded(
                child: Obx(() => controller.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(20),
                  children: [
                    const Text(
                      'Attendance',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    ...controller.attendanceList.map((attendance) {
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
                    const Text(
                      'Session Notes',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        controller.matchNotes.value,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Dynamic Location Map
                    Obx(() {
                      final coords = controller.locationCoordinates.value;
                      if (coords == null) {
                        return const SizedBox.shrink();
                      }
                      return _buildLocationCard(coords);
                    }),
                    
                    const SizedBox(height: 24),
                    
                    // Media Files (Photos from API)
                    Obx(() {
                      if (controller.mediaFiles.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Media',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          _buildMediaGrid(),
                        ],
                      );
                    }),
                    
                    const SizedBox(height: 30),
                  ],
                )),
              ),
            ],
          ),
        );
      },
    );
  }

  // Build location card with dynamic coordinates
  Widget _buildLocationCard(LatLng coordinates) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.map_outlined, size: 20, color: AppColors.greyColor),
            const SizedBox(width: 10),
            Text(
              'Location',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
              ),
            ),
            const Spacer(),
            Transform.rotate(
              angle: 90 * 3.14 / 180,
              child: Icon(Icons.cable_outlined, size: 20, color: AppColors.greyColor),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFD6A7).withAlpha(128)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0xFFFFF9F5), const Color(0xFFFFE5D9).withAlpha(78)],
            ),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 180,
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: coordinates,
                      initialZoom: 15.5,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.gym.app',
                        maxZoom: 20,
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: coordinates,
                            width: 36,
                            height: 36,
                            child: const Icon(Icons.location_on, color: Colors.red, size: 30),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Location Name
              const SizedBox(height: 12),
              Obx(() {
                if (controller.isLoadingLocation.value) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.greyColor),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Loading location...',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.greyColor,
                        ),
                      ),
                    ],
                  );
                }
                
                if (controller.locationName.value.isNotEmpty) {
                  return Row(
                    children: [
                      Icon(Icons.place, size: 16, color: AppColors.primaryColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          controller.locationName.value,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textColor,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  );
                }
                
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),
      ],
    );
  }

  // Build media grid
  Widget _buildMediaGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: controller.mediaFiles.length,
      itemBuilder: (context, index) {
        final mediaUrl = controller.mediaFiles[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CachedNetworkImage(
            imageUrl: mediaUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[200],
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[200],
              child: const Icon(Icons.image, color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttendanceItem(String name, AttendanceStatus status, String? note, String initials) {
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
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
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
}