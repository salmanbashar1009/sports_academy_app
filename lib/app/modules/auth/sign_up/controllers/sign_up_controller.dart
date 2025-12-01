import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignUpController extends GetxController {
  //TODO: Implement SignUpController

  /// Role dropdown controller
  final roleController = TextEditingController();
  final RxString selectedRole = 'Select Role'.obs;
  final List<String> roles = ['Select Role','Admin/Coach', 'Player','Parents'];


  /// Team Name dropdown controller
  final teamNameController = TextEditingController();
  final RxString selectedTeam = 'Select Team'.obs;
  final List<String> teams = ['Select Team','Strive Ladies', 'Warriors Rugby'];

  /// Sport (Admin only) dropdown controller
  final sportController = TextEditingController();
  final RxString selectedSport = 'Select Sport'.obs;
  final List<String> sports = ['Select Sport','Hurling','Gaelic Football', 'Soccer', 'Rugby'];


  final genderController = TextEditingController();
  final RxString selectGender = 'Select Gender'.obs;
  final List<String> gender = [
    'Select Gender',
    'Male',
    'Female',
  ];
  final TextEditingController dateofbirthcontroller = TextEditingController();
  final TextEditingController invitelinkController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  /// Password validation states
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

  @override
  void onClose() {
    teamNameController.dispose();
    super.onClose();
  }

}
