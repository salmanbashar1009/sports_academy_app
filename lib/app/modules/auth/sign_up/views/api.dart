import '../../../../core/services/api_services/api_service.dart';
import '../Signup_Request_Model.dart';


class AuthRepository {
  final ApiService _api = ApiService();

  Future<SignUpResponse> signUp(SignUpRequest request) async {
    final response = await _api.post<Map<String, dynamic>>(
      path: "/user",
      data: request.toJson(),
    );

    return SignUpResponse.fromJson(response!);
  }

  Future<LoginResponse> login(String email, String password) async {
    final request = LoginRequest(email: email, password: password);
    
    final response = await _api.post<Map<String, dynamic>>(
      path: "/auth/signin",
      data: request.toJson(),
    );

    return LoginResponse.fromJson(response!);
  }
}


