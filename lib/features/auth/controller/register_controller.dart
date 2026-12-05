import 'package:flutter/foundation.dart';

import '../service/auth_service.dart';

/// 注册页状态与校验；输入控制器、动画和导航留在 view。
class RegisterController extends ChangeNotifier {
  bool _loading = false;
  String? _usernameError;
  String? _passwordError;
  String? _confirmError;
  bool _disposed = false;

  void Function()? onSuccess;
  void Function(String message)? onError;
  VoidCallback? onValidationFailed;

  bool get loading => _loading;
  String? get usernameError => _usernameError;
  String? get passwordError => _passwordError;
  String? get confirmError => _confirmError;

  Future<void> register({
    required String username,
    required String password,
    required String confirmPassword,
  }) async {
    if (!_validate(
      username: username,
      password: password,
      confirmPassword: confirmPassword,
    )) {
      onValidationFailed?.call();
      return;
    }

    _loading = true;
    _notify();

    try {
      final result = await AuthService.register(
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
      debugPrint('注册失败: $e');
      onValidationFailed?.call();
      onError?.call('注册失败: $e');
    } finally {
      _loading = false;
      _notify();
    }
  }

  bool _validate({
    required String username,
    required String password,
    required String confirmPassword,
  }) {
    final trimmed = username.trim();
    String? usernameError;
    String? passwordError;
    String? confirmError;

    if (trimmed.isEmpty) {
      usernameError = '请输入用户名';
    } else if (trimmed.length < 2) {
      usernameError = '用户名至少 2 个字符';
    } else if (trimmed.length > 32) {
      usernameError = '用户名最多 32 个字符';
    }

    if (password.isEmpty) {
      passwordError = '请输入密码';
    } else if (password.length < 6) {
      passwordError = '密码至少 6 位';
    }

    if (confirmPassword.isEmpty) {
      confirmError = '请再次输入密码';
    } else if (confirmPassword != password) {
      confirmError = '两次密码输入不一致';
    }

    _usernameError = usernameError;
    _passwordError = passwordError;
    _confirmError = confirmError;
    _notify();
    return usernameError == null &&
        passwordError == null &&
        confirmError == null;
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
