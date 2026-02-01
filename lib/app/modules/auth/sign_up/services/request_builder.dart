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
          invitationToken: coachToken, // Using coachToken input for Admin token
        );
      case 'Management Team':
        return _buildManagementTeamBody(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          coachToken: coachToken,
        );
      case 'Player':
        return _buildPlayerBody(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          playerToken: playerToken,
        );
      case 'Parents':
        return _buildParentsBody(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName,
            invitationToken: playerToken); // Use playerToken input for Parents token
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
    required String invitationToken,
  }) {
    final data = AdminSignUpData(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      teamName: teamName,
      sport: sport,
      invitationToken: invitationToken,
    );
    return data.toMap();
  }

  static Map<String, dynamic> _buildManagementTeamBody({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String coachToken,
  }) {
    final data = ManagementTeamSignUpData(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      invitationToken: coachToken,
    );
    return data.toMap();
  }

  static Map<String, dynamic> _buildPlayerBody({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String playerToken,
  }) {
    final data = PlayerSignUpData(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      playerInvitationToken: playerToken,
    );
    return data.toMap();
  }

  static Map<String, dynamic> _buildParentsBody({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String invitationToken,
  }) {
    final data = ParentSignUpData(
      email: email,
      password: password,
      firstName: firstName,
      lastName: lastName,
      invitationToken: invitationToken,
    );
    return data.toMap();
  }
}
