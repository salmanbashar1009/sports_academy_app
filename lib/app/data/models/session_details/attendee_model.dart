enum AttendeeStatus { confirmed, pending, declined }

class Attendee {
  final String name;
  final String imageUrl;
  final AttendeeStatus status;

  Attendee({
    required this.name,
    required this.imageUrl,
    required this.status,
  });
}