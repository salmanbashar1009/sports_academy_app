import 'package:flutter/material.dart';
import '../models/calendar_session_model.dart';

class RecoveryCalendar extends StatelessWidget {
  final CalendarSession? session;

  const RecoveryCalendar({super.key, this.session});

  @override
  Widget build(BuildContext context) {
    final title = session?.additionalData?['title'] as String? ?? 'RECOVERY';
    final date = _formatDate(session?.date ?? DateTime.now());
    final time = _formatTime(session?.date);
    final locationName =
        session?.additionalData?['locationName'] as String? ??
        session?.locationName ??
        'N/A';
    final note =
        session?.notes ?? session?.additionalData?['note'] as String? ?? 'N/A';
    final attendance = session?.additionalData?['attendance'];

    return Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF9C27B0),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$date • $time',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          locationName,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Scrollable content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Player Attendance Section
                  SizedBox(
                    width: double.infinity,
                    child: Text(
                      'Player Attendance',
                      textAlign: TextAlign.start,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (attendance != null)
                    _buildAttendanceCard(attendance)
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
                      note,
                      textAlign: TextAlign.start,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Media Section
                  if (session?.additionalData?['media'] != null &&
                      (session!.additionalData!['media'] as List).isNotEmpty)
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
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceCard(dynamic attendance) {
    String playerName = 'N/A';
    bool? isAttending;
    String? imageUrl;
    String? absenceReason;

    // Handle different attendance data structures
    if (attendance is Map<String, dynamic>) {
      // Single attendance object structure
      final player = attendance['player'];
      if (player is Map<String, dynamic>) {
        final firstName = player['firstName'] ?? '';
        final lastName = player['lastName'] ?? '';
        playerName = '$firstName $lastName'.trim();
      }
      isAttending = attendance['isAttending'];
      absenceReason = attendance['absenceReason'];
      imageUrl = attendance['image'] ?? attendance['playerImage'];
    }

    Color statusColor = const Color(0xFFFF9800);
    String statusText = 'Pending';
    IconData statusIcon = Icons.schedule;

    if (isAttending == true) {
      statusColor = const Color(0xFF4CAF50);
      statusText = 'Attending';
      statusIcon = Icons.check_circle;
    } else if (isAttending == false) {
      statusColor = const Color(0xFFF44336);
      statusText = 'Not Attending';
      statusIcon = Icons.cancel;
    }

    Color backgroundColor = const Color(0xFFFFF3E0);
    if (isAttending == true) {
      backgroundColor = const Color(0xFFE8F5E9);
    } else if (isAttending == false) {
      backgroundColor = const Color(0xFFFFEBEE);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Player Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFE0E0E0),
              borderRadius: BorderRadius.circular(25),
              image: imageUrl != null && imageUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(imageUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: imageUrl == null || imageUrl.isEmpty
                ? const Icon(Icons.person, color: Colors.grey, size: 28)
                : null,
          ),
          const SizedBox(width: 16),
          // Player Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playerName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (absenceReason != null && absenceReason.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    absenceReason,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ],
            ),
          ),
          // Status Indicator
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(statusIcon, color: statusColor, size: 20),
              const SizedBox(height: 4),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget _buildLocationMap(dynamic location) {
  //   double lat = 0.0;
  //   double lng = 0.0;
  //   String locationName = 'N/A';
  //   // Extract lat/lng and name from location object
  //   if (location is Map<String, dynamic>) {
  //     lat = (location['lat'] ?? 0.0).toDouble();
  //     lng = (location['lng'] ?? 0.0).toDouble();
  //     locationName =
  //         location['name'] ??
  //         location['locationName'] ??
  //         location['address'] ??
  //         'N/A';
  //   }
  //   // Get location name from session if available
  //   if (session?.locationName != null && session!.locationName!.isNotEmpty) {
  //     locationName = session!.locationName!;
  //   } else if (session?.location != null &&
  //       session!.location!.isNotEmpty &&
  //       !session!.location!.contains('lat:')) {
  //     locationName = session!.location!;
  //   }
  //   return SizedBox(
  //     width: double.infinity,
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(
  //           'Location',
  //           textAlign: TextAlign.start,
  //           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //         ),
  //         const SizedBox(height: 12),
  //         if (lat != 0.0 || lng != 0.0)
  //           ClipRRect(
  //             borderRadius: BorderRadius.circular(12),
  //             child: SizedBox(
  //               height: 200,
  //               width: double.infinity,
  //               child: FlutterMap(
  //                 options: MapOptions(
  //                   initialCenter: LatLng(lat, lng),
  //                   initialZoom: 15,
  //                 ),
  //                 children: [
  //                   TileLayer(
  //                     urlTemplate:
  //                         'https://{s}.basemaps.cartocdn.com/positron/{z}/{x}/{y}{r}.png',
  //                     subdomains: const ['a', 'b', 'c'],
  //                     userAgentPackageName: 'com.example.app',
  //                   ),
  //                   MarkerLayer(
  //                     markers: [
  //                       Marker(
  //                         point: LatLng(lat, lng),
  //                         child: const Icon(
  //                           Icons.location_on,
  //                           color: Colors.red,
  //                           size: 40,
  //                         ),
  //                       ),
  //                     ],
  //                   ),
  //                 ],
  //               ),
  //             ),
  //           )
  //         else
  //           Container(
  //             width: double.infinity,
  //             padding: const EdgeInsets.all(16),
  //             decoration: BoxDecoration(
  //               color: Colors.grey[100],
  //               borderRadius: BorderRadius.circular(8),
  //             ),
  //             child: const Text(
  //               'N/A',
  //               textAlign: TextAlign.start,
  //               style: TextStyle(fontSize: 14, color: Colors.grey),
  //             ),
  //           ),
  //         const SizedBox(height: 8),
  //         Container(
  //           width: double.infinity,
  //           padding: const EdgeInsets.all(12),
  //           decoration: BoxDecoration(
  //             color: Colors.grey[50],
  //             borderRadius: BorderRadius.circular(8),
  //           ),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 locationName,
  //                 textAlign: TextAlign.start,
  //                 style: const TextStyle(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w600,
  //                 ),
  //               ),
  //               const SizedBox(height: 4),
  //               Text(
  //                 lat != 0.0 || lng != 0.0
  //                     ? 'Lat: ${lat.toStringAsFixed(4)}, Lng: ${lng.toStringAsFixed(4)}'
  //                     : 'Coordinates: N/A',
  //                 textAlign: TextAlign.start,
  //                 style: TextStyle(fontSize: 12, color: Colors.grey[600]),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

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

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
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
}
