import '../../../../core/services/api_services/api_service.dart';
import '../../../../core/urls/urls.dart';
import '../views/models/login_response_model.dart';

class LoginAuthRepository {
  final ApiService _api = ApiService();

  Future<LoginResponse> login(String email, String password) async {
    final response = await _api.post<Map<String, dynamic>>(
      path: Urls.userLogin,
      data: {
        "email": email.trim().toLowerCase(),
        "password": password.toString().trim(),
      },
    );

    return LoginResponse.fromJson(response!);
  }
}
