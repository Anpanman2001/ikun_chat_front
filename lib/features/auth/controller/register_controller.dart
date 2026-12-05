import 'package:flutter/foundation.dart';

import '../model/register_state.dart';
import '../service/auth_repository.dart';

/// 注册页 Controller：持有 State、调用 Repository、输出注册结果。
class RegisterController extends ChangeNotifier {
  RegisterController({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  bool _disposed = false;

  RegisterState _state = const RegisterState();
  RegisterState get state => _state;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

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
      _state = _state.copyWith(validationFailed: true);
      notifyListeners();
      return;
    }

    _state = _state.copyWith(loading: true, clearFailure: true);
    notifyListeners();

    try {
      final result = await _repository.register(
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
          failureMessage: result.errorMessage ?? '注册失败',
        );
      }
    } catch (e) {
      debugPrint('注册失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(
        loading: false,
        validationFailed: true,
        failureMessage: '注册失败: $e',
      );
    }
    notifyListeners();
  }

  bool _validate({
    required String username,
    required String password,
    required String confirmPassword,
  }) {
    final trimmed = username.trim();
    final usernameError = trimmed.isEmpty
        ? '请输入用户名'
        : trimmed.length < 2
        ? '用户名至少 2 个字符'
        : trimmed.length > 32
        ? '用户名最多 32 个字符'
        : null;
    final passwordError = password.isEmpty
        ? '请输入密码'
        : password.length < 6
        ? '密码至少 6 位'
        : null;
    final confirmError = confirmPassword.isEmpty
        ? '请再次输入密码'
        : confirmPassword != password
        ? '两次密码输入不一致'
        : null;

    _state = _state.copyWith(
      usernameError: usernameError,
      passwordError: passwordError,
      confirmError: confirmError,
      clearUsernameError: usernameError == null,
      clearPasswordError: passwordError == null,
      clearConfirmError: confirmError == null,
    );
    return usernameError == null &&
        passwordError == null &&
        confirmError == null;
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
