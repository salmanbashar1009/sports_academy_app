class NotificationResponse {
  final bool success;
  final String message;
  final List<NotificationData> data;

  NotificationResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((item) => NotificationData.fromJson(item))
              .toList() ??
          [],
    );
  }
}

class NotificationData {
  final String id;
  final String receiverId;
  final String title;
  final String content;
  final NotificationMetaData? data;
  bool isRead;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationData({
    required this.id,
    required this.receiverId,
    required this.title,
    required this.content,
    this.data,
    required this.isRead,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      id: json['_id'] ?? '',
      receiverId: json['receiverId'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      data: json['data'] != null
          ? NotificationMetaData.fromJson(json['data'])
          : null,
      isRead: json['isRead'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  // Helper method to get time ago string
  String getTimeAgo() {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  // Helper method to determine notification type based on title
  NotificationType getNotificationType() {
    final lowerTitle = title.toLowerCase();
    if (lowerTitle.contains('gym')) {
      return NotificationType.gym;
    } else if (lowerTitle.contains('training')) {
      return NotificationType.training;
    } else if (lowerTitle.contains('match')) {
      return NotificationType.match;
    } else if (lowerTitle.contains('recovery')) {
      return NotificationType.recovery;
    } else if (lowerTitle.contains('comment')) {
      return NotificationType.comment;
    } else {
      return NotificationType.session;
    }
  }
}

class NotificationMetaData {
  final String? sessionId;
  final DateTime? dateTime;
  final String? locationName;
  final String? note;

  NotificationMetaData({
    this.sessionId,
    this.dateTime,
    this.locationName,
    this.note,
  });

  factory NotificationMetaData.fromJson(Map<String, dynamic> json) {
    return NotificationMetaData(
      sessionId: json['sessionId'],
      dateTime: json['dateTime'] != null
          ? DateTime.parse(json['dateTime'])
          : null,
      locationName: json['locationName'],
      note: json['note'],
    );
  }
}

enum NotificationType {
  training,
  match,
  comment,
  session,
  gym,
  recovery,
}

enum NotificationActionType {
  view,
  open,
  reply,
}
