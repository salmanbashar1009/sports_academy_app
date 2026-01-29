import 'package:get/get.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';

class ForgetPasswordController extends GetxController {
  final email = ''.obs;
  final isLoading = false.obs;
  final emailError = ''.obs;

  // Validate email format
  bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // SEND OTP API CALL
  Future<void> sendOtp() async {
    // Clear previous error
    emailError.value = '';

    // Validate email
    if (email.value.isEmpty) {
      emailError.value = 'Email is required';
      print("⚠️ Email is empty");
      return;
    }

    if (!isValidEmail(email.value)) {
      emailError.value = 'Please enter a valid email address';
      print("⚠️ Invalid email format");
      return;
    }

    try {
      isLoading.value = true;

      final response = await ApiService().post(
        path: Urls.sendOtp,
        data: {"email": email.value},
      );

      print("📩 OTP Sent Response → $response");
    } catch (e) {
      print("❌ OTP Send Error → $e");
      emailError.value = 'Failed to send OTP. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
