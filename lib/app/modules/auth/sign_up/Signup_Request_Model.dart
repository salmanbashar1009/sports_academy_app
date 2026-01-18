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

  // Coach
  final String? coachPermissions;
  final String? coachInvitationToken;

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
    this.coachPermissions,
    this.coachInvitationToken,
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
      if (coachPermissions != null) "coachPermissions": coachPermissions,
      if (coachInvitationToken != null)
        "coachInvitationToken": coachInvitationToken,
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

// Login Request Model
class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {"email": email, "password": password};
  }
}

// Login Response Model
class LoginResponse {
  final bool success;
  final String message;
  final LoginData data;

  LoginResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json["success"] ?? false,
      message: json["message"] ?? "",
      data: LoginData.fromJson(json["data"] ?? {}),
    );
  }
}

class LoginData {
  final String accessToken;
  final String refreshToken;
  final UserData user;

  LoginData({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) {
    return LoginData(
      accessToken: json["accessToken"] ?? "",
      refreshToken: json["refreshToken"] ?? "",
      user: UserData.fromJson(json["user"] ?? {}),
    );
  }
}

class UserData {
  final String id;
  final String role;
  final String email;
  final String? firstName;
  final String? lastName;

  UserData({
    required this.id,
    required this.role,
    required this.email,
    this.firstName,
    this.lastName,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json["id"] ?? "",
      role: json["role"] ?? "",
      email: json["email"] ?? "",
      firstName: json["firstName"],
      lastName: json["lastName"],
    );
  }
}
