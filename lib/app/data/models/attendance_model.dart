class AttendanceModel {
  final String? id;
  final bool? isAttending;
  final String? absenceReason;
  final AttendancePlayerModel? player;

  AttendanceModel({this.id, this.isAttending, this.absenceReason, this.player});

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    final playerJson = json['player'] ?? json['playerId'];
    return AttendanceModel(
      id: json['_id'],
      isAttending: json['isAttending'],
      absenceReason: json['absenceReason'],
      player: playerJson != null
          ? AttendancePlayerModel.fromJson(playerJson)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'isAttending': isAttending,
    'absenceReason': absenceReason,
    'player': player?.toJson(),
  };
}

class AttendancePlayerModel {
  final String? id;
  final String? firstName;
  final String? lastName;

  AttendancePlayerModel({this.id, this.firstName, this.lastName});

  factory AttendancePlayerModel.fromJson(Map<String, dynamic> json) {
    return AttendancePlayerModel(
      id: json['_id'],
      firstName: json['firstName'],
      lastName: json['lastName'],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'firstName': firstName,
    'lastName': lastName,
  };

  String get fullName => '$firstName $lastName'.trim();
}
