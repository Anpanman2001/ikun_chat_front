import 'package:flutter/foundation.dart';

/// 应用环境配置。
///
/// 通过 `--dart-define=APP_BASE_URL=...` 覆盖，无需修改代码。
class AppConfig {
  const AppConfig._();

  static const String _envBaseUrl = String.fromEnvironment('APP_BASE_URL');

  static const String _androidDefaultBaseUrl = 'http://10.0.2.2:3000';
  static const String _localDefaultBaseUrl = 'http://localhost:3000';

  /// 后端地址：优先使用 `--dart-define=APP_BASE_URL=...`；
  /// 未指定时 Android 默认走模拟器宿主别名 `10.0.2.2`，
  /// 桌面 / Web / 其他平台默认 `localhost`。
  static String get baseUrl {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return _androidDefaultBaseUrl;
    }
    return _localDefaultBaseUrl;
  }

  /// 兼容旧代码的命名。
  static String get serverUrl => baseUrl;

  /// 火山引擎增长分析 AppID；为空时不初始化埋点。
  static const String analyticsAppId = String.fromEnvironment(
    'VOLC_APP_ID',
    defaultValue: '',
  );

  /// 火山引擎增长分析渠道；默认 Android。
  static const String analyticsChannel = String.fromEnvironment(
    'VOLC_CHANNEL',
    defaultValue: 'android',
  );

  /// 私有化/非云原生上报域名；为空使用 SDK 默认域名。
  static const String analyticsHost = String.fromEnvironment(
    'VOLC_HOST',
    defaultValue: '',
  );

  /// 是否开启埋点 SDK 原生日志。
  static const bool analyticsDebug = bool.fromEnvironment(
    'VOLC_DEBUG',
    defaultValue: false,
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const int maxUploadBytes = 10 * 1024 * 1024;
}
