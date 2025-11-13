
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../session_details/views/widgets/gym_location_card.dart';
import '../../../session_form/views/widgets/file_picker_conteiner.dart';
import '../../../session_form/controllers/session_form_controller.dart';
import '../controllers/training_gym_matchController.dart';

class MatchCalendar extends StatelessWidget {
  MatchCalendar({Key? key}) : super(key: key);

  final controller = Get.put(EventDetailsController());
  final fileController = Get.put(SessionFormController());

  @override
  Widget build(BuildContext context) {
    // Set match-specific data
    controller.eventTitle.value = 'League Match vs Rivals';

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
                    }).toList(),
                    const SizedBox(height: 24),
                    const Text(
                      'Match Notes',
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
                    const SizedBox(height: 12),
                    const GymLocationCard(name: 'Location'),
                    const SizedBox(height: 12),
                    FilePickerContainer(controller: fileController),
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