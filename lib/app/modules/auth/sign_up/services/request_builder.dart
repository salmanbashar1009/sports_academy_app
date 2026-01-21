import '../models/signup_models.dart';

/// Service to build API request bodies based on role
class SignUpRequestBuilder {
  /// Build signup data based on role
  static Map<String, dynamic> buildRequestBody({
    required String role,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String teamName,
    required String sport,
    required String dateOfBirth,
    required String gender,
    required String coachToken,
    required String playerToken,
  }) {
    switch (role) {
      case 'Admin':
        return _buildAdminBody(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          teamName: teamName,
          sport: sport,
        );
      case 'Management Team':
        return _buildManagementTeamBody(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          dateOfBirth: dateOfBirth,
          gender: gender,
          coachToken: coachToken,
        );
      case 'Player':
        return _buildPlayerBody(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          dateOfBirth: dateOfBirth,
          gender: gender,
          playerToken: playerToken,
        );
      default:
        return {};
    }
  }

  static Map<String, dynamic> _buildAdminBody({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String teamName,
    required String sport,
  }) {
    final data = AdminSignUpData(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      teamName: teamName,
      sport: sport,
    );
    return data.toMap();
  }

  static Map<String, dynamic> _buildManagementTeamBody({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String gender,
    required String coachToken,
  }) {
    final data = ManagementTeamSignUpData(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      invitationToken: coachToken,
    );
    return data.toMap();
  }

  static Map<String, dynamic> _buildPlayerBody({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String dateOfBirth,
    required String gender,
    required String playerToken,
  }) {
    final data = PlayerSignUpData(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      gender: gender,
      playerInvitationToken: playerToken,
    );
    return data.toMap();
  }
}
