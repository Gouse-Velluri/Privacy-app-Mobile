import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';
import '../config/app_config.dart';

class ApiErrorMapper {
  static String friendlyMessage(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final serverMsg = error.response?.data is Map ? error.response?.data['error']?.toString() : null;

      if (status == 400 && serverMsg != null) return serverMsg;
      if (status == 401) return serverMsg ?? 'Session expired or invalid credentials. Please sign in again.';
      if (status == 403) return serverMsg ?? 'Action not permitted without required consent.';
      if (status == 409) return serverMsg ?? 'An account or submission with these details already exists.';
      if (status == 429) return 'Too many requests. Please wait a moment and try again.';
      if (status != null && status >= 500) return 'Service is temporarily unavailable. Please try again shortly.';

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Request timed out. Please check your internet connection and try again.';
        case DioExceptionType.connectionError:
          return 'No internet connection or server unavailable. Please check your connection.';
        case DioExceptionType.cancel:
          return 'Request was cancelled.';
        default:
          return 'Unable to reach the service. Please try again.';
      }
    }
    return 'An unexpected error occurred. Please try again.';
  }
}

class ApiClient {
  final Dio dio;
  final FlutterSecureStorage storage;
  final _uuid = const Uuid();
  final _rng = Random();

  ApiClient({String? baseUrl})
      : storage = const FlutterSecureStorage(),
        dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
            connectTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 60),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!AppConfig.isProduction) {
            final customUrl = await storage.read(key: 'custom_api_url');
            if (customUrl != null && customUrl.isNotEmpty) {
              options.baseUrl = customUrl;
            }
          }
          options.headers['X-Request-ID'] = _uuid.v4();
          final token = await storage.read(key: 'access_token');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          // 1. Refresh expired access token once
          if (err.response?.statusCode == 401 && !err.requestOptions.path.contains('/auth/')) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final token = await storage.read(key: 'access_token');
              err.requestOptions.headers['Authorization'] = 'Bearer $token';
              final clone = await dio.fetch(err.requestOptions);
              return handler.resolve(clone);
            }
          }

          // 2. Safe exponential backoff retry ONLY for idempotent GET requests
          final isGet = err.requestOptions.method.toUpperCase() == 'GET';
          final attempt = (err.requestOptions.extra['retry_attempt'] as int?) ?? 0;
          final isTransient = err.type == DioExceptionType.connectionTimeout ||
              err.type == DioExceptionType.receiveTimeout ||
              err.type == DioExceptionType.connectionError ||
              ((err.response?.statusCode ?? 0) >= 500);

          if (isGet && isTransient && attempt < 2) {
            err.requestOptions.extra['retry_attempt'] = attempt + 1;
            final delayMs = (400 * (1 << attempt)) + _rng.nextInt(250);
            await Future.delayed(Duration(milliseconds: delayMs));
            try {
              final retryRes = await dio.fetch(err.requestOptions);
              return handler.resolve(retryRes);
            } catch (_) {}
          }

          handler.next(err);
        },
      ),
    );
  }

  Future<bool> _tryRefresh() async {
    final refreshToken = await storage.read(key: 'refresh_token');
    if (refreshToken == null) return false;
    try {
      final res = await Dio(BaseOptions(baseUrl: dio.options.baseUrl)).post(
        '/auth/refresh',
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );
      await storage.write(key: 'access_token', value: res.data['access_token']);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveTokens(String access, String refresh) async {
    await storage.write(key: 'access_token', value: access);
    await storage.write(key: 'refresh_token', value: refresh);
  }

  Future<void> clearTokens() async {
    await storage.delete(key: 'access_token');
    await storage.delete(key: 'refresh_token');
  }

  Future<void> setBaseUrl(String url) async {
    if (AppConfig.isProduction) return;
    final cleaned = url.trim().replaceAll(RegExp(r'/+$'), '');
    dio.options.baseUrl = cleaned;
    await storage.write(key: 'custom_api_url', value: cleaned);
  }
}
