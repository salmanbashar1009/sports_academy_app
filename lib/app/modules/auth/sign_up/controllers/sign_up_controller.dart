import 'package:bikelog_strive_app/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';

class SignUpController extends GetxController {
  final ApiService _api = ApiService();

  /// Loader
  final RxBool isLoading = false.obs;

  /// Role dropdown controller
  final roleController = TextEditingController();
  final RxString selectedRole = 'Select Role'.obs;
  final List<String> roles = [
    'Select Role',
    'Admin',
    'Coach',
    'Player',
    'Parents',
  ];

  /// Team Name (Admin only)
  final teamNameController = TextEditingController();

  /// Sport (Admin only)
  final sportController = TextEditingController();
  final RxString selectedSport = 'Select Sport'.obs;
  final List<String> sports = [
    'Select Sport',
    'Hurling',
    'Gaelic Football',
    'Soccer',
    'Rugby',
  ];

  /// Gender (Player only)
  // final genderController = TextEditingController();
  final RxString selectGender = 'Select Gender'.obs;
  final List<String> genders = ['Select Gender', 'Male', 'Female'];

  /// Date of birth (Player only)
  final dateOfBirthController = TextEditingController();

  /// Player invite token
  final inviteTokenController = TextEditingController();

  /// Parents invite link
  final invitelinkController = TextEditingController();

  /// Common fields
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  /// Password validation
  final hasMinLength = false.obs;
  final hasUppercase = false.obs;
  final hasLowercase = false.obs;
  final hasNumber = false.obs;
  final hasSpecialChar = false.obs;

  void validatePassword(String password) {
    hasMinLength.value = password.length >= 8 && password.length <= 10;
    hasUppercase.value = password.contains(RegExp(r'[A-Z]'));
    hasLowercase.value = password.contains(RegExp(r'[a-z]'));
    hasNumber.value = password.contains(RegExp(r'[0-9]'));
    hasSpecialChar.value = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  /// Validation before API call
  bool _validateFields() {
    // Check role selection
    if (selectedRole.value == 'Select Role') {
      Get.snackbar(
        "Error",
        "Please select a role",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    // Common field validation
    if (firstNameController.text.trim().isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter first name",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (lastNameController.text.trim().isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter last name",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (emailController.text.trim().isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter email",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (!GetUtils.isEmail(emailController.text.trim())) {
      Get.snackbar(
        "Error",
        "Please enter a valid email",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    // Admin/Coach validation
    if (selectedRole.value == "Admin") {
      if (teamNameController.text.trim().isEmpty) {
        Get.snackbar(
          "Error",
          "Please enter team name",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
      if (selectedSport.value == 'Select Sport') {
        Get.snackbar(
          "Error",
          "Please select a sport",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    }

    // Player validation
    if (selectedRole.value == "Player") {
      if (dateOfBirthController.text.trim().isEmpty) {
        Get.snackbar(
          "Error",
          "Please select date of birth",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
      if (selectGender.value == 'Select Gender') {
        Get.snackbar(
          "Error",
          "Please select gender",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
      if (inviteTokenController.text.trim().isEmpty) {
        Get.snackbar(
          "Error",
          "Please enter invite token",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    }

    // Parents validation (only if invite link is required)
    // ✅ Made optional since API shows it's optional
    // if (selectedRole.value == "Parents") {
    //   if (invitelinkController.text.trim().isEmpty) {
    //     Get.snackbar("Error", "Please enter invite link",
    //         snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red, colorText: Colors.white);
    //     return false;
    //   }
    // }

    // Password validation
    if (passwordController.text.trim().isEmpty) {
      Get.snackbar(
        "Error",
        "Please enter password",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (!hasMinLength.value ||
        !hasUppercase.value ||
        !hasLowercase.value ||
        !hasNumber.value ||
        !hasSpecialChar.value) {
      Get.snackbar(
        "Error",
        "Password does not meet requirements",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (confirmPasswordController.text.trim().isEmpty) {
      Get.snackbar(
        "Error",
        "Please confirm your password",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      Get.snackbar(
        "Error",
        "Passwords do not match",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    return true;
  }

  /// ================================
  /// SIGN UP API
  /// ================================
  Future<void> createAccount() async {
    // Validate fields first
    if (!_validateFields()) return;

    try {
      isLoading.value = true;

      final Map<String, dynamic> adminBody = {
        "role": _mapRoleToApiValue(selectedRole.value).toLowerCase(),
        "firstName": firstNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": emailController.text.trim(),
        "teamName": teamNameController.text,
        "sport": selectedSport.value.toLowerCase(),
        "signInMethod": "password",
        "password": passwordController.text,
      };
      debugPrint("AdminBody: $adminBody");
      final Map<String, dynamic> coachBody = {
        "role": _mapRoleToApiValue(selectedRole.value).toLowerCase(),
        "firstName": firstNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": emailController.text.trim(),
        "dateOfBirth": dateOfBirthController.text.trim(),
        "gender": selectGender.value.toLowerCase(),
        "invitationToken": inviteTokenController.text.trim(),
        "signInMethod": "password",
        "password": passwordController.text,
      };
      debugPrint("CoachBody: $coachBody");

      final Map<String, dynamic> playerBody = {
        "role": _mapRoleToApiValue(selectedRole.value).toLowerCase(),
        "firstName": firstNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": emailController.text.trim(),
        "dateOfBirth": dateOfBirthController.text.trim(),
        "gender": selectGender.value.toLowerCase(),
        "invitationToken": inviteTokenController.text.trim(),
        "signInMethod": "password",
        "password": passwordController.text,
      };

      final Map<String, dynamic> parentBody = {
        "role": _mapRoleToApiValue(selectedRole.value).toLowerCase(),
        "firstName": firstNameController.text.trim(),
        "lastName": lastNameController.text.trim(),
        "email": emailController.text.trim(),
        "dateOfBirth": dateOfBirthController.text.trim(),
        "gender": selectGender.value.toLowerCase(),
        "invitationToken": inviteTokenController.text.trim(),
        "signInMethod": "password",
        "password": passwordController.text,
      };

      Map<String, dynamic> selectedBody() {
        switch (selectedRole.value) {
          case 'Admin':
            return adminBody;
          case 'Coach':
            return coachBody;
          case 'Player':
            return playerBody;
          case 'Parent':
            return parentBody;
          default:
            return {};
        }
      }

      // /// Admin section
      // if (selectedRole.value == "Admin/Coach") {
      //   adminCoachBody["teamName"] = teamNameController.text.trim();
      //   adminCoachBody["sport"] = _mapSportToApiValue(selectedSport.value);
      // }
      //
      // /// Player section
      // if (selectedRole.value == "Player") {
      //   adminCoachBody["age"] = _calculateAge();
      //   adminCoachBody["gender"] = selectGender.value.toLowerCase();
      //   adminCoachBody["playerInvitationToken"] = inviteTokenController.text.trim();
      // }
      //
      // /// Parent section
      // if (selectedRole.value == "Parents" && invitelinkController.text.trim().isNotEmpty) {
      //   adminCoachBody["inviteLink"] = invitelinkController.text.trim();
      // }

      debugPrint("Request Body: $adminBody"); // Debug log

      final response = await _api.post<Map<String, dynamic>>(
        path: "/user",
        data: selectedBody(),
      );

      debugPrint("Response: $response"); // Debug log

      Get.snackbar(
        "Success",
        response?["message"] ?? "Account created successfully",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      // Clear fields after success
      _clearFields();

      // ✅ Navigate to login or home page
      Get.offAllNamed(Routes.signIn); // Uncomment and adjust route as needed
    } catch (e) {
      debugPrint("Error: $e"); // Debug log
      // Get.snackbar(
      //   "Error",
      //   e.toString(),
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: Colors.red,
      //   colorText: Colors.white,
      // );
    } finally {
      isLoading.value = false;
    }
  }

  /// Convert UI role to API role
  String _mapRoleToApiValue(String role) {
    if (role == "Admin") return "admin";
    if (role == "Coach") return "coach";
    if (role == "Player") return "player";
    if (role == "Parents") return "parent";
    return "user";
  }

  /// Auto age calculation
  int calculateAge(String date) {
    try {
      // ✅ Now parsing YYYY-MM-DD format
      final parts = date.split('-');
      if (parts.length != 3) return 0;

      final year = int.parse(parts[0]);
      final month = int.parse(parts[1]);
      final day = int.parse(parts[2]);

      final dob = DateTime(year, month, day);
      final now = DateTime.now();

      int age = now.year - dob.year;
      if (now.month < dob.month ||
          (now.month == dob.month && now.day < dob.day)) {
        age--;
      }
      return age;
    } catch (e) {
      debugPrint("Age calculation error: $e");
      return 0;
    }
  }

  /// Clear all fields
  void _clearFields() {
    firstNameController.clear();
    lastNameController.clear();
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    teamNameController.clear();
    dateOfBirthController.clear();
    inviteTokenController.clear();
    invitelinkController.clear();
    selectedRole.value = 'Select Role';
    selectedSport.value = 'Select Sport';
    selectGender.value = 'Select Gender';
  }

  @override
  void onClose() {
    roleController.dispose();
    teamNameController.dispose();
    sportController.dispose();
    dateOfBirthController.dispose();
    inviteTokenController.dispose();
    invitelinkController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
