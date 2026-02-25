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
        final errorMsg = _parseErrorResponse(response.data);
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
        final errorMsg = _parseErrorResponse(response);
        SessionFormValidators.showError(errorMsg);
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ Error: $e');
      debugPrint('📋 Stack: $stack');

      // Try to extract validation details from exception
      if (e is ApiException && e.data != null) {
        final errorMsg = _parseErrorResponse(e.data);
        SessionFormValidators.showError(errorMsg);
        return false;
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
        final errorMsg = _parseErrorResponse(response);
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
        final errorMsg = _parseErrorResponse(response.data);
        SessionFormValidators.showError(errorMsg);
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ NETWORK ERROR: $e\n$stack');
      SessionFormValidators.showError('Network error: $e');
      return false;
    }
  }

  /// Map API internal field names to user-friendly display names
  String _getFriendlyFieldName(String path) {
    // Remove 'body.' prefix and skip indices like '[0]'
    final cleanPath = path
        .replaceAll('body.', '')
        .replaceAll(RegExp(r'\[\d+\]'), '');

    switch (cleanPath) {
      case 'locationName':
        return 'location';
      case 'dateTime':
      case 'datetime':
        return 'date and time';
      case 'intensity':
        return 'intensity';
      case 'durationInMinutes':
        return 'duration';
      case 'note':
        return 'notes';
      case 'assignPlayers':
      case 'attendance':
        return 'players';
      case 'opponentTeamName':
        return 'opponent team';
      case 'competition':
        return 'competition';
      case 'teamId':
        return 'team';
      case 'type':
        return 'session type';
      case 'sport':
        return 'sport';
      default:
        // Fallback: convert camelCase to spaces and lowercase
        return cleanPath
            .replaceAllMapped(
              RegExp(r'([A-Z])'),
              (match) => ' ${match.group(0)}',
            )
            .trim()
            .toLowerCase();
    }
  }

  /// Parse the error response data to a user-friendly message
  String _parseErrorResponse(dynamic errorData) {
    if (errorData is Map) {
      // 1. Check for structured error collections (Zod/Express style)
      final errorSources = errorData['errorSources'];
      if (errorSources is List && errorSources.isNotEmpty) {
        final firstError = errorSources.first;
        if (firstError is Map) {
          final message = firstError['message']?.toString().toLowerCase() ?? '';
          final path = firstError['path']?.toString() ?? '';

          if (path.isNotEmpty) {
            final field = _getFriendlyFieldName(path);

            // Check if it's a "required" error or technical "nudge" error
            if (message.contains('required') ||
                message.contains('undefined') ||
                message.contains('invalid input') ||
                message.contains('expected')) {
              return 'Missing $field';
            }

            // Otherwise combine field and message in a clean way
            return '$field: $message';
          }

          if (message.isNotEmpty) return message;
        }
      }

      // 2. Check for a direct 'message' field
      if (errorData.containsKey('message')) {
        return errorData['message'].toString();
      }
    }

    return 'An error occurred';
  }
}
