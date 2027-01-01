import 'package:flutter/foundation.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/utils/app_logger.dart';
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
    if (_state.loading) return;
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
        AnalyticsService.instance.setUser(_repository.userId);
        AnalyticsService.instance.event(AnalyticsEvents.registerSuccess);
        _state = _state.copyWith(loading: false, succeeded: true);
      } else {
        AnalyticsService.instance.event(AnalyticsEvents.registerFailure, {
          'reason': result.code ?? 'unknown',
        });
        _state = _state.copyWith(
          loading: false,
          validationFailed: true,
          failureMessage: result.errorMessage ?? AppL10n.require.registerFailed,
        );
      }
    } catch (e) {
      AppLogger.error('Register', '注册失败', e);
      if (_disposed) return;
      _state = _state.copyWith(
        loading: false,
        validationFailed: true,
        failureMessage: AppL10n.require.registerFailedDetail('$e'),
      );
    }
    notifyListeners();
  }

  bool _validate({
    required String username,
    required String password,
    required String confirmPassword,
  }) {
    final l10n = AppL10n.require;
    final trimmed = username.trim();
    final usernameError = trimmed.isEmpty
        ? l10n.commonUsernameRequired
        : trimmed.length < _Constants.usernameMinLength
        ? l10n.registerUsernameTooShort
        : trimmed.length > _Constants.usernameMaxLength
        ? l10n.registerUsernameTooLong
        : null;
    final passwordError = password.isEmpty
        ? l10n.commonPasswordRequired
        : password.length < _Constants.passwordMinLength
        ? l10n.registerPasswordTooShort
        : null;
    final confirmError = confirmPassword.isEmpty
        ? l10n.commonConfirmPasswordRequired
        : confirmPassword != password
        ? l10n.registerPasswordMismatch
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

  void clearConfirmError() {
    if (_state.confirmError == null) return;
    _state = _state.copyWith(clearConfirmError: true);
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
  static const int usernameMaxLength = 32;
  static const int passwordMinLength = 6;
}
