import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../localization/app_l10n.dart';
import '../utils/app_logger.dart';
import 'api_result.dart';
import 'auth_state.dart';

/// 全局唯一的网络客户端：统一 baseUrl、header、鉴权、重试与错误解析。
class ApiClient {
  ApiClient({Dio? dio, AuthState? authState, int? maxRetries})
    : _dio = dio ?? _buildDio(),
      authState = authState ?? AuthState(),
      _maxRetries = maxRetries ?? AppConfig.maxRetries;

  static final ApiClient instance = ApiClient();

  final Dio _dio;
  final AuthState authState;
  final int _maxRetries;

  static Dio _buildDio() => Dio(
    BaseOptions(
      baseUrl: AppConfig.baseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      responseType: ResponseType.json,
      headers: const {'ngrok-skip-browser-warning': 'true'},
    ),
  );

  Future<ApiResult<T>> get<T>(
    String path, {
    required T Function(dynamic) fromJson,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    bool notifyUnauthorized = true,
    bool retry = true,
  }) => _request(
    'GET',
    path,
    fromJson: fromJson,
    queryParameters: queryParameters,
    auth: auth,
    notifyUnauthorized: notifyUnauthorized,
    allowRetry: retry,
  );

  Future<ApiResult<T>> post<T>(
    String path, {
    required T Function(dynamic) fromJson,
    Object? data,
    bool auth = true,
    bool retry = false,
  }) => _request(
    'POST',
    path,
    fromJson: fromJson,
    data: data,
    auth: auth,
    allowRetry: retry,
  );

  Future<ApiResult<T>> put<T>(
    String path, {
    required T Function(dynamic) fromJson,
    Object? data,
    bool auth = true,
    bool retry = false,
  }) => _request(
    'PUT',
    path,
    fromJson: fromJson,
    data: data,
    auth: auth,
    allowRetry: retry,
  );

  Future<ApiResult<T>> upload<T>(
    String path, {
    required String filePath,
    required String field,
    required T Function(dynamic) fromJson,
  }) async {
    final formData = FormData.fromMap({
      field: await MultipartFile.fromFile(filePath),
    });
    return _request('POST', path, fromJson: fromJson, data: formData);
  }

  Future<ApiResult<T>> _request<T>(
    String method,
    String path, {
    required T Function(dynamic) fromJson,
    Object? data,
    Map<String, dynamic>? queryParameters,
    bool auth = true,
    bool notifyUnauthorized = true,
    bool allowRetry = false,
  }) async {
    for (var attempt = 0; attempt <= _maxRetries; attempt++) {
      try {
        final headers = <String, String>{};
        if (auth && authState.isLoggedIn) {
          headers['Authorization'] = 'Bearer ${authState.token}';
        }
        final response = await _dio.request<dynamic>(
          path,
          data: data,
          queryParameters: queryParameters,
          options: Options(method: method, headers: headers),
        );
        return ApiSuccess(fromJson(response.data));
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        if (status == 401 || status == 403) {
          if (auth && notifyUnauthorized) {
            authState.onUnauthorized?.call();
          }
          return ApiFailure(
            _messageOf(
              e.response?.data,
              AppL10n.current?.errorSessionExpired ?? '登录已过期，请重新登录',
            ),
            statusCode: status,
          );
        }
        final message = _messageOf(e.response?.data, _networkMessage(e));
        if (allowRetry && attempt < _maxRetries && _shouldRetry(e)) {
          await Future<void>.delayed(Duration(seconds: attempt + 1));
          continue;
        }
        return ApiFailure(message, statusCode: status);
      } catch (e) {
        AppLogger.error('ApiClient', '请求 $method $path 失败', e);
        return ApiFailure(AppL10n.current?.errorRequestFailed ?? '请求失败');
      }
    }
    return ApiFailure(AppL10n.current?.errorRequestFailed ?? '请求失败');
  }

  bool _shouldRetry(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.connectionError ||
      (e.response?.statusCode ?? 0) >= _Constants.serverErrorMinStatus;

  String _networkMessage(DioException e) {
    final l10n = AppL10n.current;
    return switch (e.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout =>
        l10n?.errorConnectionTimeout ?? '连接超时，请检查网络',
      DioExceptionType.receiveTimeout => l10n?.errorServerTimeout ?? '服务器响应超时',
      DioExceptionType.connectionError =>
        l10n?.errorNetworkUnavailable ?? '网络连接失败，请检查网络',
      _ => l10n?.errorRetryLater ?? '请求失败，请稍后重试',
    };
  }

  static String _messageOf(dynamic body, String fallback) {
    if (body is Map && body['error'] != null) return body['error'].toString();
    return fallback;
  }
}

abstract class _Constants {
  static const int serverErrorMinStatus = 500;
}
