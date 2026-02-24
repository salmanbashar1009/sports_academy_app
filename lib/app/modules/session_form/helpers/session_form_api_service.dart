import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:bikelog_strive_app/app/core/urls/urls.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_service.dart';
import 'package:bikelog_strive_app/app/core/services/api_services/api_exception.dart';
import 'package:bikelog_strive_app/app/modules/session_form/helpers/session_form_validators.dart';

/// Handles all API requests for session form operations
class SessionFormApiService {
  final ApiService _api = ApiService();
  final Dio _dio = Dio();

  /// Fetch team members for the given team ID
  Future<List<Map<String, dynamic>>> fetchTeamMembers(
    String teamId,
    String? token,
  ) async {
    try {
      debugPrint('📤 Fetching team members for teamId: $teamId');

      final response = await _api.get<Map<String, dynamic>>(
        path: Urls.getTeamMembers(teamId),
      );

      if (response != null && response['success'] == true) {
        final members = <Map<String, dynamic>>[];
        final data = response['data'] as Map<String, dynamic>?;
        final membersList = data?['members'] as List<dynamic>?;

        if (membersList != null) {
          for (var member in membersList) {
            if (member is Map<String, dynamic>) {
              members.add(member);
            }
          }
        }

        debugPrint('✅ Loaded ${members.length} members');
        return members;
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching team members: $e');
      return [];
    }
  }

  /// Fetch all teams list for opponent selection
  Future<List<Map<String, dynamic>>> fetchOpponentTeams(String teamId) async {
    try {
      debugPrint('📤 Fetching team name list for teamId: $teamId');
      final response = await _api.get<Map<String, dynamic>>(
        path: '/team/$teamId/name-list',
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as List<dynamic>?;
        if (data != null) {
          final teams = data.map((e) => e as Map<String, dynamic>).toList();
          debugPrint('✅ Loaded ${teams.length} opponent teams');
          return teams;
        }
      }
      return [];
    } catch (e) {
      debugPrint('❌ Error fetching opponent teams: $e');
      return [];
    }
  }

  /// Create a match session
  Future<bool> createMatchSession({
    required String token,
    required String formDataJson,
  }) async {
    try {
      debugPrint('📤 Creating match session');

      var formData = FormData.fromMap({'data': formDataJson});

      var headers = {'Authorization': token};

      final response = await _dio.request(
        '${Urls.baseUrl}/matchSession',
        options: Options(
          method: 'POST',
          headers: headers,
          validateStatus: (status) => true,
        ),
        data: formData,
      );

      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Match session created successfully!');
        return true;
      } else {
        final errorData = response.data;
        if (errorData is Map) {
          final errorSources = errorData['errorSources'];
          if (errorSources is List && errorSources.isNotEmpty) {
            final firstError = errorSources.first;
            if (firstError is Map && firstError.containsKey('message')) {
              String msg = firstError['message'].toString();
              if (firstError.containsKey('path')) {
                String path = firstError['path']
                    .toString()
                    .replaceAll('body.', '')
                    .replaceAll(RegExp(r'\[\d+\]'), '');
                msg = '$path: $msg';
              }
              SessionFormValidators.showError(msg);
              return false;
            }
          }
        }

        final errorMsg = response.data?['message'] ?? 'Unknown error';
        SessionFormValidators.showError(errorMsg);
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ NETWORK ERROR: $e\n$stack');
      SessionFormValidators.showError('Network error: $e');
      return false;
    }
  }

  /// Create a training/recovery/gym session
  Future<bool> createSession({
    required String token,
    required String formDataJson,
  }) async {
    try {
      debugPrint('📤 Creating session (without media)');
      debugPrint('📋 Payload: $formDataJson');

      final formData = FormData.fromMap({'data': formDataJson});

      final response = await _api.post<Map<String, dynamic>>(
        path: '/sessions',
        data: formData,
      );

      debugPrint('📥 Response: $response');

      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        debugPrint('✅ Session created successfully!');
        return true;
      } else {
        final errorSources = response?['errorSources'];
        if (errorSources is List && errorSources.isNotEmpty) {
          final firstError = errorSources.first;
          if (firstError is Map && firstError.containsKey('message')) {
            String msg = firstError['message'].toString();
            if (firstError.containsKey('path')) {
              String path = firstError['path']
                  .toString()
                  .replaceAll('body.', '')
                  .replaceAll(RegExp(r'\[\d+\]'), '');
              msg = '$path: $msg';
            }
            SessionFormValidators.showError(msg);
            return false;
          }
        }

        final errorMsg = response?['message'] ?? 'Failed to create session';
        SessionFormValidators.showError(errorMsg);
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ Error: $e');
      debugPrint('📋 Stack: $stack');

      // Try to extract validation details from exception
      if (e is ApiException && e.data != null) {
        final errorData = e.data;
        if (errorData is Map) {
          final errorSources = errorData['errorSources'];
          if (errorSources is List && errorSources.isNotEmpty) {
            final firstError = errorSources.first;
            if (firstError is Map && firstError.containsKey('message')) {
              String msg = firstError['message'].toString();
              if (firstError.containsKey('path')) {
                String path = firstError['path']
                    .toString()
                    .replaceAll('body.', '')
                    .replaceAll(RegExp(r'\[\d+\]'), '');
                msg = '$path: $msg';
              }
              SessionFormValidators.showError(msg);
              return false;
            }
          }
          if (errorData.containsKey('message')) {
            SessionFormValidators.showError(errorData['message'].toString());
            return false;
          }
        }
      }

      SessionFormValidators.showError('An error occurred');
      return false;
    }
  }

  /// Fetch full session details by session ID for editing
  Future<Map<String, dynamic>?> getSessionDetails(String sessionId) async {
    try {
      debugPrint('📤 Fetching session details for ID: $sessionId');

      final response = await _api.get<Map<String, dynamic>>(
        path: '/sessions/$sessionId',
      );

      if (response != null && response['success'] == true) {
        final data = response['data'] as Map<String, dynamic>?;
        if (data != null) {
          debugPrint('✅ Full session details loaded');
          return data;
        }
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error fetching session details: $e');
      return null;
    }
  }

  /// Update a training/recovery/gym session
  Future<bool> updateSession({
    required String sessionId,
    required String token,
    required String formDataJson,
  }) async {
    try {
      debugPrint('📤 Updating session: $sessionId');
      debugPrint('📋 Payload: $formDataJson');

      final formData = FormData.fromMap({'data': formDataJson});

      final response = await _api.put<Map<String, dynamic>>(
        path: '/sessions/$sessionId',
        data: formData,
      );

      debugPrint('📥 Response: $response');

      if (response != null &&
          (response['success'] == true || response['success'] == 'true')) {
        debugPrint('✅ Session updated successfully!');
        return true;
      } else {
        final errorSources = response?['errorSources'];
        if (errorSources is List && errorSources.isNotEmpty) {
          final firstError = errorSources.first;
          if (firstError is Map && firstError.containsKey('message')) {
            String msg = firstError['message'].toString();
            if (firstError.containsKey('path')) {
              String path = firstError['path']
                  .toString()
                  .replaceAll('body.', '')
                  .replaceAll(RegExp(r'\[\d+\]'), '');
              msg = '$path: $msg';
            }
            SessionFormValidators.showError(msg);
            return false;
          }
        }

        final errorMsg = response?['message'] ?? 'Failed to update session';
        SessionFormValidators.showError(errorMsg);
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ Error: $e');
      debugPrint('📋 Stack: $stack');
      SessionFormValidators.showError('An error occurred');
      return false;
    }
  }

  /// Update a match session
  Future<bool> updateMatchSession({
    required String sessionId,
    required String token,
    required String formDataJson,
  }) async {
    try {
      debugPrint('📤 Updating match session: $sessionId');

      var formData = FormData.fromMap({'data': formDataJson});

      var headers = {'Authorization': token};

      final response = await _dio.request(
        '${Urls.baseUrl}/matchSession/$sessionId',
        options: Options(
          method: 'PUT',
          headers: headers,
          validateStatus: (status) => true,
        ),
        data: formData,
      );

      debugPrint('📥 Response status: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ Match session updated successfully!');
        return true;
      } else {
        final errorData = response.data;
        if (errorData is Map) {
          final errorSources = errorData['errorSources'];
          if (errorSources is List && errorSources.isNotEmpty) {
            final firstError = errorSources.first;
            if (firstError is Map && firstError.containsKey('message')) {
              String msg = firstError['message'].toString();
              if (firstError.containsKey('path')) {
                String path = firstError['path']
                    .toString()
                    .replaceAll('body.', '')
                    .replaceAll(RegExp(r'\[\d+\]'), '');
                msg = '$path: $msg';
              }
              SessionFormValidators.showError(msg);
              return false;
            }
          }
        }

        final errorMsg = response.data?['message'] ?? 'Unknown error';
        SessionFormValidators.showError(errorMsg);
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ NETWORK ERROR: $e\n$stack');
      SessionFormValidators.showError('Network error: $e');
      return false;
    }
  }
}
