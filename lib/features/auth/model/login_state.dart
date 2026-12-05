/// 登录页完整状态。
class LoginState {
  const LoginState({
    this.loading = false,
    this.usernameError,
    this.passwordError,
    this.failureMessage,
    this.validationFailed = false,
    this.succeeded = false,
  });

  final bool loading;
  final String? usernameError;
  final String? passwordError;
  final String? failureMessage;
  final bool validationFailed;
  final bool succeeded;

  LoginState copyWith({
    bool? loading,
    String? usernameError,
    String? passwordError,
    String? failureMessage,
    bool? validationFailed,
    bool? succeeded,
    bool clearSucceeded = false,
    bool clearUsernameError = false,
    bool clearPasswordError = false,
    bool clearFailure = false,
    bool clearValidationFailed = false,
  }) {
    return LoginState(
      loading: loading ?? this.loading,
      usernameError: clearUsernameError
          ? null
          : (usernameError ?? this.usernameError),
      passwordError: clearPasswordError
          ? null
          : (passwordError ?? this.passwordError),
      failureMessage: clearFailure
          ? null
          : (failureMessage ?? this.failureMessage),
      validationFailed: clearValidationFailed
          ? false
          : (validationFailed ?? this.validationFailed),
      succeeded: clearSucceeded ? false : (succeeded ?? this.succeeded),
    );
  }
}
