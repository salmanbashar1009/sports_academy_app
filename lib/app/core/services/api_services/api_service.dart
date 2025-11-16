// lib/core/services/api_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import 'api_exception.dart';



class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Dio _dio = Dio();
  final _storage = const FlutterSecureStorage();
  static const String _tokenKey = 'auth_token';
  static const String baseUrl = 'https://api.yourapp.com'; // Change

  void init() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 20)
      ..receiveTimeout = const Duration(seconds: 20)
      ..headers = {'Content-Type': 'application/json'};

    // === Interceptors ===
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await getValidToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response?.statusCode == 401) {
          await _handleUnauthorized();
        }
        handler.next(e);
      },
    ));

    // Logging
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => Get.log(obj.toString()),
      ));
    }
  }

  // =============================================
  // TOKEN MANAGEMENT
  // =============================================

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getRawToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
    Get.offAllNamed('/login');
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
      final payload = json.decode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      final exp = payload['exp'] as int?;
      if (exp == null) return true;
      return exp > DateTime.now().millisecondsSinceEpoch ~/ 1000;
    } catch (e) {
      return false;
    }
  }

  Future<void> _handleUnauthorized() async {
    await logout();
    if (Get.currentRoute != '/login') {
      Get.snackbar('Session Expired', 'Please login again.', duration: const Duration(seconds: 3));
    }
  }

  // =============================================
  // API METHODS
  // =============================================

  Future<T> get<T>(
      String path, {
        Map<String, dynamic>? query,
        CancelToken? cancelToken,
      }) async {
    try {
      final response = await _dio.get(path, queryParameters: query, cancelToken: cancelToken);
      return response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<T> post<T>(
      String path,
      dynamic data, {
        CancelToken? cancelToken,
      }) async {
    try {
      final response = await _dio.post(path, data: data, cancelToken: cancelToken);
      return response.data as T;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Add put, delete, upload, etc. as needed

  ApiException _handleError(DioException e) {
    String message = 'Network error';
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Connection timeout';
        break;
      case DioExceptionType.connectionError:
        if (e.error is SocketException) {
          message = 'No internet connection';
        }
        break;
      case DioExceptionType.badResponse:
        final data = e.response?.data;
        message = data is Map ? data['message'] ?? 'Server error' : 'Server error';
        break;
      case DioExceptionType.cancel:
        message = 'Request cancelled';
        break;
      default:
        message = e.message ?? 'Unknown error';
    }
    return ApiException(message, statusCode: e.response?.statusCode, data: e.response?.data);
  }
}