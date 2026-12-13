
import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_config.dart';

class ApiClient {
  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.getToken();

          final isPublicAuthRequest =
              options.path.endsWith('/auth/login') ||
              options.path.endsWith('/auth/register');

          if (!isPublicAuthRequest &&
              token != null &&
              token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
        onError: (error, handler) async {
          final isPublicAuthRequest =
              error.requestOptions.path.endsWith('/auth/login') ||
              error.requestOptions.path.endsWith('/auth/register');

          if (error.response?.statusCode == 401 &&
              !isPublicAuthRequest) {
            await tokenStorage.deleteToken();
          }

          handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();

  late final Dio dio;

  final TokenStorage tokenStorage = TokenStorage.instance;

  String get baseUrl => ApiConfig.baseUrl;

  String _normalizePath(String path) {
    final normalized = path.startsWith('/') ? path : '/$path';
    final prefix = ApiConfig.apiPrefix;

    if (normalized == prefix ||
        normalized.startsWith('$prefix/')) {
      return normalized;
    }

    return '$prefix$normalized';
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    return dio.get<T>(
      _normalizePath(path),
      queryParameters: queryParameters,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
  }) {
    return dio.post<T>(
      _normalizePath(path),
      data: data,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
  }) {
    return dio.put<T>(
      _normalizePath(path),
      data: data,
    );
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
  }) {
    return dio.patch<T>(
      _normalizePath(path),
      data: data,
    );
  }

  Future<Response<T>> delete<T>(String path) {
    return dio.delete<T>(_normalizePath(path));
  }
}
