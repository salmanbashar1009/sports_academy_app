import 'package:bikelog_strive_app/app/core/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../routes/app_pages.dart';
import '../services/validation_service.dart';
import '../services/request_builder.dart';

class SignUpController extends GetxController {
  final ApiService _api = ApiService();

  /// Loader
  final RxBool isLoading = false.obs;

  /// Role dropdown controller
  final roleController = TextEditingController();
  final RxString selectedRole = 'Admin'.obs;
  final List<String> roles = [
    'Select Role',
    'Admin',
    'Management Team',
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
    'Australian Football',
    'Soccer',
    'Rugby',
  ];

  /// Coach fields
  final coachInvitationTokenController = TextEditingController();

  /// Gender (Player only)
  final RxString selectGender = 'Select Gender'.obs;
  final List<String> genders = ['Select Gender', 'Male', 'Female'];

  /// Date of birth (Player only)
  final dateOfBirthController = TextEditingController();

  /// Player invite token
  final inviteTokenController = TextEditingController();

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
    hasMinLength.value = password.length >= 8;
    hasUppercase.value = password.contains(RegExp(r'[A-Z]'));
    hasLowercase.value = password.contains(RegExp(r'[a-z]'));
    hasNumber.value = password.contains(RegExp(r'[0-9]'));
    hasSpecialChar.value = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
  }

  /// Validate all fields using the validation service
  bool _validateFields() {
    // Validate common fields
    final commonError = SignUpValidationService.validateCommonFields(
      firstName: firstNameController.text,
      lastName: lastNameController.text,
      email: emailController.text,
      password: passwordController.text,
      confirmPassword: confirmPasswordController.text,
      hasMinLength: hasMinLength.value,
      hasUppercase: hasUppercase.value,
      hasLowercase: hasLowercase.value,
      hasNumber: hasNumber.value,
      hasSpecialChar: hasSpecialChar.value,
      selectedRole: selectedRole.value,
    );

    if (commonError != null) return false;

    // Validate role-specific fields
    final validator = SignUpValidationService.getValidator(
      role: selectedRole.value,
      teamName: teamNameController.text,
      sport: selectedSport.value,
      dateOfBirth: dateOfBirthController.text,
      gender: selectGender.value,
      coachToken: coachInvitationTokenController.text,
      playerToken: inviteTokenController.text,
    );

    final roleError = SignUpValidationService.validateRoleSpecific(validator);
    return roleError == null;
  }

  /// ================================
  /// SIGN UP API
  /// ================================
  Future<void> createAccount() async {
    // Validate fields first
    if (!_validateFields()) return;

    try {
      isLoading.value = true;

      // Build the request body using the request builder
      final requestBody = SignUpRequestBuilder.buildRequestBody(
        role: selectedRole.value,
        email: emailController.text.trim(),
        password: passwordController.text,
        firstName: firstNameController.text.trim(),
        lastName: lastNameController.text.trim(),
        teamName: teamNameController.text,
        sport: selectedSport.value,
        dateOfBirth: dateOfBirthController.text.trim(),
        gender: selectGender.value,
        coachToken: coachInvitationTokenController.text.trim(),
        playerToken: inviteTokenController.text.trim(),
      );

      debugPrint("Request Body: $requestBody");

      final response = await _api.post<Map<String, dynamic>>(
        path: "/user",
        data: requestBody,
      );

      debugPrint("Response: $response");

      if (response!['success'] == true) {
        debugPrint("User created successfully");
        // Fluttertoast.showToast(
        //   msg: response["message"] ?? "Account created successfully",
        //   toastLength: Toast.LENGTH_SHORT,
        //   gravity: ToastGravity.BOTTOM,
        //   timeInSecForIosWeb: 1,
        //   backgroundColor: Colors.green,
        //   textColor: Colors.white,
        //   fontSize: 16.0,
        // );
        Utils.showSuccessMsg(msg: response['message'] ?? 'Account created successfully');

        _clearFields();
        Get.offAllNamed(Routes.signIn);
      } else {
        debugPrint("Failed to create user");
        // final message = response['message'] ?? 'Something went wrong';
        Utils.showErrorMsg(msg: 'Something went wrong');
        // Fluttertoast.showToast(
        //   msg: message,
        //   toastLength: Toast.LENGTH_SHORT,
        //   gravity: ToastGravity.BOTTOM,
        //   timeInSecForIosWeb: 1,
        //   backgroundColor: Colors.red,
        //   textColor: Colors.white,
        //   fontSize: 16.0,
        // );
      }
    } catch (e) {
      debugPrint("Error: $e");
      Utils.showErrorMsg(msg: 'Error!, Try again');
      // Fluttertoast.showToast(
      //   msg: e.toString(),
      //   toastLength: Toast.LENGTH_SHORT,
      //   gravity: ToastGravity.BOTTOM,
      //   timeInSecForIosWeb: 1,
      //   backgroundColor: Colors.red,
      //   textColor: Colors.white,
      //   fontSize: 16.0,
      // );
    } finally {
      isLoading.value = false;
    }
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
    selectedRole.value = 'Admin';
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
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
