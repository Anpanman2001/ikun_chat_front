/// 应用环境配置。
///
/// 通过 `--dart-define=APP_BASE_URL=...` 覆盖，无需修改代码。
class AppConfig {
  const AppConfig._();

  static const String baseUrl = String.fromEnvironment(
    'APP_BASE_URL',
    defaultValue: 'https://sharpener-hydrated-mammogram.ngrok-free.dev',
  );

  /// 兼容旧代码的命名。
  static String get serverUrl => baseUrl;

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;
  static const int maxUploadBytes = 10 * 1024 * 1024;
}
