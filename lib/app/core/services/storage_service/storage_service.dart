// lib/core/services/storage_service.dart

import 'package:get_storage/get_storage.dart';

class StorageService {
  Future<void> removeAuthToken() async => await _box.remove(_authTokenKey);
  static final StorageService _instance = StorageService._internal();
                                                                                                                                                      factory StorageService() => _instance;
  StorageService._internal();

  final _box = GetStorage();
  static const String _onboardingKey = 'onboarding_seen';
  static const String _authTokenKey = 'auth_token';

  Future<void> init() async => await GetStorage.init();

  bool get isOnboardingSeen => _box.read(_onboardingKey) ?? false;
  String? get authToken => _box.read(_authTokenKey);
  Future<void> saveAuthToken(String token) async =>
      await _box.write(_authTokenKey, token);

  Future<void> markOnboardingSeen() async =>
      await _box.write(_onboardingKey, true);
}
