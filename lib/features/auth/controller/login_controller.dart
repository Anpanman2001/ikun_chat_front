import 'package:flutter/foundation.dart';

import '../service/auth_service.dart';

/// 登录页状态与校验；输入控制器、动画和导航留在 view。
class LoginController extends ChangeNotifier {
  bool _loading = false;
  String? _usernameError;
  String? _passwordError;
  bool _disposed = false;

  void Function()? onSuccess;
  void Function(String message)? onError;
  VoidCallback? onValidationFailed;

  bool get loading => _loading;
  String? get usernameError => _usernameError;
  String? get passwordError => _passwordError;
  String? get userId => AuthService.userId;
  String? get userName => AuthService.userName;

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (!_validate(username: username, password: password)) {
      onValidationFailed?.call();
      return;
    }

    _loading = true;
    _notify();

    try {
      final result = await AuthService.login(
        username: username.trim(),
        password: password,
      );
      if (result.isSuccess) {
        onSuccess?.call();
      } else {
        onValidationFailed?.call();
        final message = result.errorMessage;
        if (message != null && message.isNotEmpty) {
          onError?.call(message);
        }
      }
    } catch (e) {
      debugPrint('登录失败: $e');
      onValidationFailed?.call();
      onError?.call('登录失败: $e');
    } finally {
      _loading = false;
      _notify();
    }
  }

  bool _validate({required String username, required String password}) {
    final trimmed = username.trim();
    String? usernameError;
    String? passwordError;

    if (trimmed.isEmpty) {
      usernameError = '请输入坤名';
    } else if (trimmed.length < 2) {
      usernameError = '用户名至少 2 个字符';
    }

    if (password.isEmpty) {
      passwordError = '请输入密码';
    }

    _usernameError = usernameError;
    _passwordError = passwordError;
    _notify();
    return usernameError == null && passwordError == null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
