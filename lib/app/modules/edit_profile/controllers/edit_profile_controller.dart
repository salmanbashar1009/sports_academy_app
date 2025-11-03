import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EditProfileController extends GetxController {
  // Existing controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  // New: For phone number
  RxString initialPhoneNumber = ''.obs;
  RxString initialCountryDialCode = '+1'.obs; // Default to US
  RxString initialCountryCode = 'US'.obs;

  @override
  void onInit() {
    super.onInit();

    // Prefill other fields
    nameController.text = 'John Lee';
    emailController.text = 'johnlee@example.com';
    locationController.text = 'London';

    // Prefill phone number (example: +1 123 456 78 90)
    initialPhoneNumber.value = '1234567890'; // Only digits
    initialCountryDialCode.value = '+88';
    initialCountryCode.value = 'BD';
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    locationController.dispose();
    super.onClose();
  }
}