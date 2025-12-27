import 'package:bikelog_strive_app/app/modules/auth/sign_in/views/models/user_model.dart';
import 'package:json_annotation/json_annotation.dart';


part 'auth_data.g.dart';

@JsonSerializable()
class AuthData {
  final String accessToken;
  final String refreshToken;
  final User user;

  AuthData({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  factory AuthData.fromJson(Map<String, dynamic> json) =>
      _$AuthDataFromJson(json);

  Map<String, dynamic> toJson() => _$AuthDataToJson(this);
}
