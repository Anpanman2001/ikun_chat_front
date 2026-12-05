import 'package:flutter/foundation.dart';

import '../model/login_state.dart';
import '../service/auth_repository.dart';

/// 登录页 Controller：持有 State、调用 Repository、输出登录结果。
class LoginController extends ChangeNotifier {
  LoginController({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  bool _disposed = false;

  LoginState _state = const LoginState();
  LoginState get state => _state;

  String? get userId => _repository.userId;
  String? get userName => _repository.userName;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    if (!_validate(username: username, password: password)) {
      _state = _state.copyWith(validationFailed: true);
      notifyListeners();
      return;
    }

    _state = _state.copyWith(loading: true, clearFailure: true);
    notifyListeners();

    try {
      final result = await _repository.login(
        username: username.trim(),
        password: password,
      );
      if (_disposed) return;
      if (result.isSuccess) {
        _state = _state.copyWith(loading: false, succeeded: true);
      } else {
        _state = _state.copyWith(
          loading: false,
          validationFailed: true,
          failureMessage: result.errorMessage ?? '登录失败',
        );
      }
    } catch (e) {
      debugPrint('登录失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(
        loading: false,
        validationFailed: true,
        failureMessage: '登录失败: $e',
      );
    }
    notifyListeners();
  }

  bool _validate({required String username, required String password}) {
    final trimmed = username.trim();
    final usernameError = trimmed.isEmpty
        ? '请输入坤名'
        : trimmed.length < 2
        ? '用户名至少 2 个字符'
        : null;
    final passwordError = password.isEmpty ? '请输入密码' : null;

    _state = _state.copyWith(
      usernameError: usernameError,
      passwordError: passwordError,
      clearUsernameError: usernameError == null,
      clearPasswordError: passwordError == null,
    );
    return usernameError == null && passwordError == null;
  }

  void clearValidationFailed() =>
      _state = _state.copyWith(clearValidationFailed: true);
  void clearFailure() => _state = _state.copyWith(clearFailure: true);
  void clearSucceeded() => _state = _state.copyWith(clearSucceeded: true);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
