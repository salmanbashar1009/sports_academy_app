import 'attendance_analytics_model.dart';

class PlayerListModel {
  final bool success;
  final String message;
  final List<PlayerInfo> data;

  PlayerListModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory PlayerListModel.fromJson(Map<String, dynamic> json) {
    return PlayerListModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => PlayerInfo.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PlayerInfo {
  final Player player;
  final String? position; // e.g., "Midfielder", "Forward", etc.
  final String? jerseyNumber;

  PlayerInfo({
    required this.player,
    this.position,
    this.jerseyNumber,
  });

  factory PlayerInfo.fromJson(Map<String, dynamic> json) {
    return PlayerInfo(
      player: Player.fromJson(json['player'] ?? json),
      position: json['position'],
      jerseyNumber: json['jerseyNumber']?.toString(),
    );
  }

  // Helper getter for display name
  String get displayName {
    final firstName = player.firstName;
    final lastName = player.lastName;
    if (lastName.isEmpty) {
      return firstName;
    }
    return '$firstName $lastName'.trim();
  }

  // Helper getter for initials (for avatar when no image)
  String get initials {
    final firstName = player.firstName;
    final lastName = player.lastName;
    
    if (firstName.isEmpty) return '?';
    
    if (lastName.isEmpty) {
      return firstName[0].toUpperCase();
    }
    
    return '${firstName[0]}${lastName[0]}'.toUpperCase();
  }
}
