/// Role enumeration
enum UserRole {
  admin('Admin', 'admin'),
  managementTeam('Management Team', 'coach'),
  player('Player', 'player');

  final String displayName;
  final String apiValue;

  const UserRole(this.displayName, this.apiValue);

  static UserRole fromDisplay(String displayName) {
    return UserRole.values.firstWhere(
      (role) => role.displayName == displayName,
      orElse: () => UserRole.player,
    );
  }
}

/// Common signup fields
class SignUpCommonData {
  final String email;
  final String password;
  final String firstName;
  final String lastName;

  SignUpCommonData({
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
  });

  Map<String, dynamic> toMap() => {
    'email': email,
    'password': password,
    'signInMethod': 'password',
    'firstName': firstName,
    'lastName': lastName,
  };
}

/// Admin specific data
class AdminSignUpData extends SignUpCommonData {
  final String teamName;
  final String sport;

  AdminSignUpData({
    required super.email,
    required super.password,
    required super.firstName,
    required super.lastName,
    required this.teamName,
    required this.sport,
  });

  /// Convert display sport name to API format
  static String _mapSportToApi(String displaySport) {
    final sportMap = {
      'Soccer': 'soccer',
      'Rugby': 'rugby',
      'Gaelic Football': 'gaelic',
      'Hurling': 'hurling',
      'Australian Football': 'australianFootball',
    };
    return sportMap[displaySport] ?? displaySport.toLowerCase();
  }

  @override
  Map<String, dynamic> toMap() => {
    ...super.toMap(),
    'role': UserRole.admin.apiValue,
    'teamName': teamName,
    'sport': _mapSportToApi(sport),
  };
}

/// Management Team specific data
class ManagementTeamSignUpData extends SignUpCommonData {
  final String dateOfBirth;
  final String gender;
  final String invitationToken;

  ManagementTeamSignUpData({
    required super.email,
    required super.password,
    required super.firstName,
    required super.lastName,
    required this.dateOfBirth,
    required this.gender,
    required this.invitationToken,
  });

  @override
  Map<String, dynamic> toMap() => {
    ...super.toMap(),
    'role': UserRole.managementTeam.apiValue,
    'coachPermissions': '000000000',
    'dateOfBirth': dateOfBirth,
    'gender': gender.toLowerCase(),
    'invitationToken': invitationToken,
  };
}

/// Player specific data
class PlayerSignUpData extends SignUpCommonData {
  final String dateOfBirth;
  final String gender;
  final String playerInvitationToken;

  PlayerSignUpData({
    required super.email,
    required super.password,
    required super.firstName,
    required super.lastName,
    required this.dateOfBirth,
    required this.gender,
    required this.playerInvitationToken,
  });

  @override
  Map<String, dynamic> toMap() => {
    ...super.toMap(),
    'role': UserRole.player.apiValue,
    'age': 20,
    'playerInvitationToken': playerInvitationToken,
    'gender': gender,
  };
}
