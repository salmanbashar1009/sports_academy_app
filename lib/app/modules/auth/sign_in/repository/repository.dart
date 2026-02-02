import 'package:flutter/material.dart';
import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../views/models/login_request_model.dart';
import '../views/models/login_response_model.dart';

class LoginAuthRepository {
  final ApiService _api = ApiService();

  /// Login with email and password
  Future<LoginResponse> login(String email, String password) async {
    try {
      debugPrint('📤 Logging in with email: $email');

      final loginRequest = LoginRequest(email: email, password: password);

      final response = await _api.post(
        path: Urls.userLogin,
        data: loginRequest.toJson(),
      );

      if (response == null) {
        throw Exception('Login response is null');
      }

      debugPrint('📥 Login Response: $response');

      // Handle different response types
      if (response is Map<String, dynamic>) {
        final loginResponse = LoginResponse.fromJson(response);
        debugPrint('✅ Login successful: ${loginResponse.data.user.email}');
        return loginResponse;
      } else {
        throw Exception('Invalid response format: ${response.runtimeType}');
      }
    } catch (e, stack) {
      debugPrint('❌ Login error: $e');
      debugPrint('Stack: $stack');
      rethrow;
    }
  }
}
