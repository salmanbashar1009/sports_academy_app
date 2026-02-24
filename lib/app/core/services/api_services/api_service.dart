// lib/core/services/api_service.dart

import 'dart:convert';
import 'dart:io';
// import 'package:bikelog_strive_app/app/routes/app_pages.dart'; // Removed to avoid circular dependency
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:http/http.dart' as http;
import '../../urls/urls.dart';
import 'api_exception.dart';
import 'package:bikelog_strive_app/app/core/services/storage_service/storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;
  final _storage = const FlutterSecureStorage();
  FlutterSecureStorage get storage => _storage;
  static const String _tokenKey = 'auth_token';

  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _normalizeBaseUrl(Urls.baseUrl),
        connectTimeout: const Duration(seconds: 90),
        receiveTimeout: const Duration(seconds: 90),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  // --------------------------------------------------------------
  // Base URL Cleaner
  // --------------------------------------------------------------
  String _normalizeBaseUrl(String url) {
    if (url.isEmpty) throw ArgumentError('baseUrl cannot be empty.');

    String cleaned = url.trim();

    if (!cleaned.startsWith('http://') && !cleaned.startsWith('https://')) {
      cleaned = 'https://$cleaned';
    }

    if (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }

    debugPrint('API Base URL: $cleaned');
    return cleaned;
  }

  /// --------------------------------------------------------------
  /// Interceptors
  /// --------------------------------------------------------------

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          /// 1️⃣ Explicit flag wins (BEST PRACTICE)
          final requiresAuth = options.headers['requiresAuth'] ?? true;

          if (requiresAuth == false) {
            options.headers.remove('requiresAuth'); // clean header
            return handler.next(options);
          }

          /// 2️⃣ Fallback for legacy / safety (optional but recommended)
          const publicPaths = [
            'login',
            'register',
            'signin',
            'signup',
            'reset-password',
          ];

          final isPublic = publicPaths.any(
            (path) => options.path.contains(path),
          );

          if (isPublic) {
            if (kDebugMode) {
              debugPrint('⚠️ Public endpoint detected → ${options.path}');
            }
            return handler.next(options);
          }

          /// 3️⃣ Attach token for protected APIs
          final token = await getValidToken();

          if (token != null) {
            options.headers['Authorization'] = token;
            debugPrint('🔑 Auth Token attached to request: ${options.path}');
          } else {
            debugPrint('⚠️ No Auth Token found for request: ${options.path}');
          }

          return handler.next(options);
        },
        onError: (error, handler) {
          // Only logout if it's a true authentication failure (invalid/expired token)
          // NOT for authorization failures (permission denied)
          if (error.response?.statusCode == 401) {
            final responseData = error.response?.data;

            // Check if it's a token validation error vs permission error
            bool isTokenError = false;
            if (responseData is Map) {
              final message =
                  responseData['message']?.toString().toLowerCase() ?? '';
              // Token-related errors
              isTokenError =
                  message.contains('token') ||
                  message.contains('unauthorized') ||
                  message.contains('invalid') ||
                  message.contains('expired');
            }

            // Only logout for actual token issues, not permission issues
            if (isTokenError) {
              _handleUnauthorized();
            }
          }
          handler.next(error);
        },
      ),
    );

    /// 4️⃣ Logging interceptor
    if (kDebugMode) {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          logPrint: (obj) => debugPrint(obj.toString()),
        ),
      );
    }
  }

  /// --------------------------------------------------------------
  /// TOKEN FUNCTIONS
  /// --------------------------------------------------------------
  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getRawToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<String?> getValidToken() async {
    final token = await getRawToken();
    if (token == null || token.isEmpty) return null;

    if (!_isTokenValid(token)) {
      await logout();
      return null;
    }

    return token;
  }

  bool _isTokenValid(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return false;

      final payloadJson = utf8.decode(
        base64Url.decode(base64Url.normalize(parts[1])),
      );
      final payload = json.decode(payloadJson);

      final exp = payload['exp'] as int?;
      if (exp == null) return false;

      final isValid = exp > DateTime.now().millisecondsSinceEpoch ~/ 1000;
      debugPrint('Token exp: $exp, isValid: $isValid');
      return isValid;
    } catch (e) {
      debugPrint('❌ Error decoding token: $e');
      return false;
    }
  }

  // --------------------------------------------------------------
  // LOGOUT
  // --------------------------------------------------------------
  Future<void> logout() async {
    Get.offAllNamed('/splash');
    await _storage.delete(key: _tokenKey);
    try {
      final storageService = StorageService();
      await storageService.removeAuthToken();
    } catch (_) {}
  }

  void _handleUnauthorized() async {
    await logout();

    if (Get.currentRoute != '/sign-in') {
      Get.snackbar(
        'Please login again.',
        '',
        duration: const Duration(seconds: 3),
      );
    }
  }

  // --------------------------------------------------------------
  // GET Method (UPDATED)
  // --------------------------------------------------------------
  Future<T?> get<T>({
    required String path,
    Map<String, dynamic>? query,
    String? token,
    bool rawToken = false,
  }) async {
    try {
      Options options = Options(headers: {});

      if (token != null) {
        options.headers!["Authorization"] = rawToken ? token : "Bearer $token";
        debugPrint(
          "🔐 Custom Authorization Header Added → ${options.headers!["Authorization"]}",
        );
      }

      return (await _dio.get<T>(
        path,
        queryParameters: query,
        options: options,
      )).data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --------------------------------------------------------------
  // POST Method (UPDATED)
  // --------------------------------------------------------------
  Future<T?> post<T>({
    required String path,
    dynamic data,
    String? token,
    bool rawToken = false,
  }) async {
    try {
      Options options = Options(headers: {});

      if (token != null) {
        options.headers!["Authorization"] = rawToken ? token : "Bearer $token";
        debugPrint(
          "🔐 Custom Authorization Header Added → ${options.headers!["Authorization"]}",
        );
      }

      if (data is FormData) {
        options.contentType = Headers.multipartFormDataContentType;
        options.headers?.remove(Headers.contentTypeHeader);
      }

      return (await _dio.post<T>(path, data: data, options: options)).data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --------------------------------------------------------------
  // PATCH Method
  // --------------------------------------------------------------
  Future<T?> patch<T>({
    required String path,
    dynamic data,
    String? token,
    bool rawToken = false,
  }) async {
    try {
      Options options = Options(headers: {});

      if (token != null) {
        options.headers!["Authorization"] = rawToken ? token : "Bearer $token";
        debugPrint(
          "🔐 Custom Authorization Header Added → ${options.headers!["Authorization"]}",
        );
      }

      if (data is FormData) {
        options.contentType = Headers.multipartFormDataContentType;
        options.headers?.remove(Headers.contentTypeHeader);
      }

      return (await _dio.patch<T>(path, data: data, options: options)).data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --------------------------------------------------------------
  // PUT Method
  // --------------------------------------------------------------
  Future<T?> put<T>({
    required String path,
    dynamic data,
    String? token,
    bool rawToken = false,
  }) async {
    try {
      Options options = Options(headers: {});

      if (token != null) {
        options.headers!["Authorization"] = rawToken ? token : "Bearer $token";
        debugPrint(
          "🔐 Custom Authorization Header Added → ${options.headers!["Authorization"]}",
        );
      }

      if (data is FormData) {
        options.contentType = Headers.multipartFormDataContentType;
        options.headers?.remove(Headers.contentTypeHeader);
      }

      return (await _dio.put<T>(path, data: data, options: options)).data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --------------------------------------------------------------
  // DELETE Method
  // --------------------------------------------------------------
  Future<T?> delete<T>({
    required String path,
    dynamic data,
    String? token,
    bool rawToken = false,
  }) async {
    try {
      Options options = Options(headers: {});

      if (token != null) {
        options.headers!["Authorization"] = rawToken ? token : "Bearer $token";
        debugPrint(
          "🔐 Custom Authorization Header Added → ${options.headers!["Authorization"]}",
        );
      }

      debugPrint("🗑️ DELETE request to: $path");
      return (await _dio.delete<T>(path, data: data, options: options)).data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // --------------------------------------------------------------
  // ERROR HANDLER
  // --------------------------------------------------------------
  ApiException _handleError(DioException e) {
    String message = "Network error";
    final data = e.response?.data;

    if (e.type == DioExceptionType.connectionError ||
        e.error is SocketException) {
      message = "No internet connection";
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      message = "Connection timeout";
    } else if (e.response != null) {
      if (data is Map && data['message'] != null) {
        message = data['message'].toString();
      } else if (data is Map &&
          data['errors'] != null &&
          data['errors'] is Map) {
        final errors = data['errors'] as Map;
        message = errors.values.first is List
            ? errors.values.first[0]
            : errors.values.first.toString();
      } else if (data is String) {
        message = data;
      } else {
        message = "Server error (${e.response?.statusCode})";
      }
    }

    debugPrint("API ERROR: $message");
    return ApiException(
      message,
      statusCode: e.response?.statusCode,
      data: data,
    );
  }

  /// Create/Update Training Session with multipart/form-data
  Future<Map<String, dynamic>?> createTrainingSession({
    required String path,
    required FormData formData,
    String? token,
    bool rawToken = false,
    String method = 'POST', // Added method parameter
  }) async {
    try {
      final Map<String, dynamic>? res;

      if (method == 'PATCH') {
        res = await patch<Map<String, dynamic>>(
          path: path,
          data: formData,
          token: token,
          rawToken: rawToken,
        );
      } else {
        res = await post<Map<String, dynamic>>(
          path: path,
          data: formData,
          token: token,
          rawToken: rawToken,
        );
      }

      return res;
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> multipart<T>({
    required String path,
    required Map<String, String> fields,
    List<http.MultipartFile>? files,
    String method = 'POST',
  }) async {
    final uri = Uri.parse(path);
    final request = http.MultipartRequest(method, uri);

    request.fields.addAll(fields);
    if (files != null) {
      request.files.addAll(files);
    }

    // Add headers if needed
    final token = await _storage.read(key: _tokenKey);
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
      debugPrint('🔑 Added Authorization header to multipart request');
    } else {
      debugPrint('⚠️ No token found for multipart request');
    }

    // Add API key if needed (optional)
    // request.headers['x-api-key'] = 'your_api_key';

    debugPrint('🚀 Sending Multipart Request: $method $uri');
    debugPrint('📂 Fields: ${request.fields}');
    if (files != null) {
      for (var f in files) {
        debugPrint('📎 File: ${f.field} -> ${f.filename}');
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    debugPrint('📥 Multipart Response Code: ${response.statusCode}');
    debugPrint('📄 Multipart Response Body: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed with status: ${response.statusCode}');
    }
  }

  // --------------------------------------------------------------
  // CHILDREN
  // --------------------------------------------------------------
  Future<Map<String, dynamic>?> getChildren() async {
    try {
      return await get<Map<String, dynamic>>(path: Urls.getChildren());
    } catch (e) {
      debugPrint('❌ Error fetching children: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> createChild(Map<String, dynamic> data) async {
    try {
      return await post<Map<String, dynamic>>(
        path: Urls.createChild(),
        data: data,
      );
    } catch (e) {
      debugPrint('❌ Error creating child: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> updateChild(
    String childId,
    Map<String, dynamic> data,
  ) async {
    try {
      return await patch<Map<String, dynamic>>(
        path: Urls.updateChild(childId),
        data: data,
      );
    } catch (e) {
      debugPrint('❌ Error updating child: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> deleteChild(String childId) async {
    try {
      return await delete<Map<String, dynamic>>(
        path: Urls.deleteChild(childId),
      );
    } catch (e) {
      debugPrint('❌ Error deleting child: $e');
      rethrow;
    }
  }

  // --------------------------------------------------------------
  // NOTIFICATIONS
  // --------------------------------------------------------------
  Future<Map<String, dynamic>?> fetchNotifications() async {
    try {
      return await get<Map<String, dynamic>>(path: Urls.notifications);
    } catch (e) {
      debugPrint('❌ Error fetching notifications: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> markNotificationsAsRead() async {
    try {
      return await patch<Map<String, dynamic>>(
        path: Urls.markNotificationsRead,
      );
    } catch (e) {
      debugPrint('❌ Error marking notifications as read: $e');
      return null;
    }
  }
}
