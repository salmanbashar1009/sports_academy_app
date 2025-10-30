import 'package:flutter/material.dart';

import '../../../../data/models/session_details/attendee_model.dart';

class AttendeeAvatar extends StatelessWidget {
  final Attendee attendee;

  const AttendeeAvatar({super.key, required this.attendee});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          children: [

            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: NetworkImage(attendee.imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: _getStatusColor(),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFFF5EB),
                    width: 2,
                  ),
                ),
                child: _getStatusIcon(),
              ),
            ),
          ],
        ),
        // const SizedBox(height: 8),
        Text(
          attendee.name,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (attendee.status) {
      case AttendeeStatus.confirmed:
        return const Color(0xFF10B981);
      case AttendeeStatus.pending:
        return const Color(0xFFF59E0B);
      case AttendeeStatus.declined:
        return const Color(0xFFEF4444);
    }
  }

  Widget _getStatusIcon() {
    switch (attendee.status) {
      case AttendeeStatus.confirmed:
        return const Icon(
          Icons.check,
          size: 16,
          color: Colors.white,
        );
      case AttendeeStatus.pending:
        return const Icon(
          Icons.access_time,
          size: 16,
          color: Colors.white,
        );
      case AttendeeStatus.declined:
        return const Icon(
          Icons.close,
          size: 16,
          color: Colors.white,
        );
    }
  }
}