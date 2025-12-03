


class SignUpRequest {
  final String email;
  final String password;
  final String signInMethod;
  final String firstName;
  final String lastName;
  final String role;

  // Admin
  final String? teamName;
  final String? sport;

  // Player
  final int? age;
  final String? playerInvitationToken;

  // Parent
  final String? inviteLink;

  SignUpRequest({
    required this.email,
    required this.password,
    this.signInMethod = "password",
    required this.firstName,
    required this.lastName,
    required this.role,
    this.teamName,
    this.sport,
    this.age,
    this.playerInvitationToken,
    this.inviteLink,
  });

  Map<String, dynamic> toJson() {
    return {
      "email": email,
      "password": password,
      "signInMethod": signInMethod,
      "firstName": firstName,
      "lastName": lastName,
      "role": role.toLowerCase(), // must be lowercase
      if (teamName != null) "teamName": teamName,
      if (sport != null) "sport": sport,
      if (age != null) "age": age,
      if (playerInvitationToken != null)
        "playerInvitationToken": playerInvitationToken,
      if (inviteLink != null) "inviteLink": inviteLink,
    };
  }
}



//Signup Response Model


class SignUpResponse {
  final bool success;
  final String message;
  final Map<String, dynamic> data;

  SignUpResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory SignUpResponse.fromJson(Map<String, dynamic> json) {
    return SignUpResponse(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: json["data"] ?? {},
    );
  }
}
