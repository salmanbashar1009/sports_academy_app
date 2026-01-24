import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Abstract base validator
abstract class RoleValidator {
  String get role;
  String validateRoleSpecific();
}

/// Admin validator
class AdminValidator implements RoleValidator {
  final String teamName;
  final String selectedSport;

  AdminValidator({required this.teamName, required this.selectedSport});

  @override
  String get role => 'Admin';

  @override
  String validateRoleSpecific() {
    if (teamName.trim().isEmpty) {
      return "Please enter team name";
    }
    if (selectedSport == 'Select Sport') {
      return "Please select a sport";
    }
    return '';
  }
}

/// Management Team validator
class ManagementTeamValidator implements RoleValidator {
  final String dateOfBirth;
  final String gender;
  final String coachInvitationToken;

  ManagementTeamValidator({
    required this.dateOfBirth,
    required this.gender,
    required this.coachInvitationToken,
  });

  @override
  String get role => 'Management Team';

  @override
  String validateRoleSpecific() {
    if (dateOfBirth.trim().isEmpty) {
      return "Please select date of birth";
    }
    if (gender == 'Select Gender') {
      return "Please select gender";
    }
    if (coachInvitationToken.trim().isEmpty) {
      return "Please enter management team invitation token";
    }
    return '';
  }
}

/// Player validator
class PlayerValidator implements RoleValidator {
  final String dateOfBirth;
  final String gender;
  final String playerInvitationToken;

  PlayerValidator({
    required this.dateOfBirth,
    required this.gender,
    required this.playerInvitationToken,
  });

  @override
  String get role => 'Player';

  @override
  String validateRoleSpecific() {
    if (dateOfBirth.trim().isEmpty) {
      return "Please select date of birth";
    }
    if (gender == 'Select Gender') {
      return "Please select gender";
    }
    if (playerInvitationToken.trim().isEmpty) {
      return "Please enter invite token";
    }
    return '';
  }
}

/// Main validation service
class SignUpValidationService {
  static String showError(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
    return message;
  }

  /// Validate common fields
  static String? validateCommonFields({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String confirmPassword,
    required bool hasMinLength,
    required bool hasUppercase,
    required bool hasLowercase,
    required bool hasNumber,
    required bool hasSpecialChar,
    required String selectedRole,
  }) {
    // Role validation
    if (selectedRole == 'Select Role') {
      return showError("Please select a role");
    }

    // First name validation
    if (firstName.trim().isEmpty) {
      return showError("Please enter first name");
    }

    // Last name validation
    if (lastName.trim().isEmpty) {
      return showError("Please enter last name");
    }

    // Email validation
    if (email.trim().isEmpty) {
      return showError("Please enter email");
    }

    if (!GetUtils.isEmail(email.trim())) {
      return showError("Please enter a valid email");
    }

    // Password validation
    if (password.trim().isEmpty) {
      return showError("Please enter password");
    }

    if (!hasMinLength ||
        !hasUppercase ||
        !hasLowercase ||
        !hasNumber ||
        !hasSpecialChar) {
      return showError("Password does not meet requirements");
    }

    // Confirm password validation
    if (confirmPassword.trim().isEmpty) {
      return showError("Please confirm your password");
    }

    if (password.trim() != confirmPassword.trim()) {
      return showError("Passwords do not match");
    }

    return null;
  }

  /// Validate role-specific fields
  static String? validateRoleSpecific(RoleValidator validator) {
    final error = validator.validateRoleSpecific();
    return error.isEmpty ? null : showError(error);
  }

  /// Factory to get the right validator
  static RoleValidator getValidator({
    required String role,
    required String teamName,
    required String sport,
    required String dateOfBirth,
    required String gender,
    required String coachToken,
    required String playerToken,
  }) {
    switch (role) {
      case 'Admin':
        return AdminValidator(teamName: teamName, selectedSport: sport);
      case 'Management Team':
        return ManagementTeamValidator(
          dateOfBirth: dateOfBirth,
          gender: gender,
          coachInvitationToken: coachToken,
        );
      case 'Player':
        return PlayerValidator(
          dateOfBirth: dateOfBirth,
          gender: gender,
          playerInvitationToken: playerToken,
        );
      default:
        return PlayerValidator(
          dateOfBirth: dateOfBirth,
          gender: gender,
          playerInvitationToken: playerToken,
        );
    }
  }
}
