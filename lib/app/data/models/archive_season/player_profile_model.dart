// player_profile_model.dart
class PlayerProfile {
  final String name;
  final String position;
  final String attendance;
  final String stats;

  PlayerProfile({
    required this.name,
    required this.position,
    required this.attendance,
    required this.stats,
  });

  factory PlayerProfile.fromJson(Map<String, dynamic> json) {
    return PlayerProfile(
      name: json['name'] ?? '',
      position: json['position'] ?? '',
      attendance: json['attendance'] ?? '',
      stats: json['stats'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'position': position,
      'attendance': attendance,
      'stats': stats,
    };
  }
}
