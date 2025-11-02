import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProfileController extends GetxController {
  //TODO: Implement EditProfileController

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Prefill values here (from API, storage, or Get.arguments)
    nameController.text = 'John Lee';
    emailController.text = 'johnlee@example.com';
    locationController.text = 'London';
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    locationController.dispose();
    super.onClose();
  }
}
