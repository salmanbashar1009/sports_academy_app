// lib/core/services/storage_service.dart

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

class StorageService {
  Future<void> removeAuthToken() async => await _box.remove(_authTokenKey);
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final _box = GetStorage();
  static const String _onboardingKey = 'onboarding_seen';
  static const String _authTokenKey = 'auth_token';
  static const String _teamIdKey = 'team_id';
  static const String _playerIdKey = 'player_id';
  static const String _roleKey = 'role';
  static const String _sportKey = 'sport';
  static const String _teamMembersKey = 'team_members';
  static const String _refreshTokenKey = 'refresh_token';

  Future<void> init() async => await GetStorage.init();

  bool get isOnboardingSeen => _box.read(_onboardingKey) ?? false;
  String? get authToken => _box.read(_authTokenKey);
  String? get teamId => _box.read(_teamIdKey);
  String? get playerId => _box.read(_playerIdKey);
  String? get userId => _box.read('userId');
  String? get sport => _box.read(_sportKey);

  String get userRole {
    final role = _box.read(_roleKey) ?? 'coach';
    debugPrint('📖 StorageService.userRole → Reading from GetStorage: "$role"');
    return role;
  }

  bool get isStaff {
    final role = userRole.toLowerCase();
    return [
      'coach',
      'admin',
      'selector',
      'stat',
      'strengthcoach',
    ].contains(role);
  }

  bool get isAdministrativeRole => isStaff;

  Future<void> saveAuthToken(String token) async =>
      await _box.write(_authTokenKey, token);

  Future<void> saveTeamId(String id) async => await _box.write(_teamIdKey, id);

  Future<void> savePlayerId(String id) async =>
      await _box.write(_playerIdKey, id);

  Future<void> saveSport(String sportName) async =>
      await _box.write(_sportKey, sportName);

  Future<void> saveRole(String role) async {
    debugPrint('💾 StorageService.saveRole → Saving to GetStorage: "$role"');
    await _box.write(_roleKey, role);

    // Verify it was saved
    final saved = _box.read(_roleKey);
    debugPrint('✅ StorageService.saveRole → Verified: "$saved"');
  }

  Future<void> saveTeamMembers(List<Map<String, dynamic>> members) async {
    await _box.write(_teamMembersKey, members);
    debugPrint(
      '💾 StorageService.saveTeamMembers → Saved ${members.length} members',
    );
  }

  List<Map<String, dynamic>> getTeamMembers() {
    final members = _box.read<List>(_teamMembersKey);
    if (members != null) {
      return List<Map<String, dynamic>>.from(
        members.map((item) => Map<String, dynamic>.from(item as Map)),
      );
    }
    return [];
  }

  Future<void> saveRefreshToken(String token) async =>
      await _box.write(_refreshTokenKey, token);

  String? get refreshToken => _box.read(_refreshTokenKey);

  Future<void> markOnboardingSeen() async =>
      await _box.write(_onboardingKey, true);
}
