import 'package:flutter/foundation.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/utils/app_logger.dart';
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
    if (_state.loading) return;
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
        AnalyticsService.instance.setUser(userId);
        AnalyticsService.instance.event(AnalyticsEvents.loginSuccess);
        _state = _state.copyWith(loading: false, succeeded: true);
      } else {
        AnalyticsService.instance.event(AnalyticsEvents.loginFailure, {
          'reason': result.code ?? 'unknown',
        });
        _state = _state.copyWith(
          loading: false,
          validationFailed: true,
          failureMessage: result.errorMessage ?? AppL10n.require.loginFailed,
        );
      }
    } catch (e) {
      AppLogger.error('Login', '登录失败', e);
      if (_disposed) return;
      _state = _state.copyWith(
        loading: false,
        validationFailed: true,
        failureMessage: AppL10n.require.loginFailedDetail('$e'),
      );
    }
    notifyListeners();
  }

  bool _validate({required String username, required String password}) {
    final l10n = AppL10n.require;
    final trimmed = username.trim();
    final usernameError = trimmed.isEmpty
        ? l10n.loginUsernameRequired
        : trimmed.length < _Constants.usernameMinLength
        ? l10n.loginUsernameTooShort
        : null;
    final passwordError = password.isEmpty ? l10n.commonPasswordRequired : null;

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

  void clearUsernameError() {
    if (_state.usernameError == null) return;
    _state = _state.copyWith(clearUsernameError: true);
    notifyListeners();
  }

  void clearPasswordError() {
    if (_state.passwordError == null) return;
    _state = _state.copyWith(clearPasswordError: true);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

abstract class _Constants {
  static const int usernameMinLength = 2;
}
