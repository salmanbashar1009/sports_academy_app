// training_session_model.dart
class TrainingSession {
  final String title;
  final String date;
  final String time;
  final int players;
  final String location;
  final bool completed;

  TrainingSession({
    required this.title,
    required this.date,
    required this.time,
    required this.players,
    required this.location,
    required this.completed,
  });

  factory TrainingSession.fromJson(Map<String, dynamic> json) {
    return TrainingSession(
      title: json['title'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      players: json['players'] ?? 0,
      location: json['location'] ?? '',
      completed: json['completed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'date': date,
      'time': time,
      'players': players,
      'location': location,
      'completed': completed,
    };
  }
}