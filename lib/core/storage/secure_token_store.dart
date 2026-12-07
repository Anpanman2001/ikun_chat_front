import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 登录令牌的安全存储边界。
abstract class SecureTokenStore {
  const SecureTokenStore();

  factory SecureTokenStore.flutter() => _FlutterSecureTokenStore();

  Future<String?> read();

  Future<void> write(String token);

  Future<void> delete();
}

class _FlutterSecureTokenStore extends SecureTokenStore {
  static const _key = 'auth_token';

  @override
  Future<String?> read() => const FlutterSecureStorage().read(key: _key);

  @override
  Future<void> write(String token) =>
      const FlutterSecureStorage().write(key: _key, value: token);

  @override
  Future<void> delete() => const FlutterSecureStorage().delete(key: _key);
}
