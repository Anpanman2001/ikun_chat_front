/// 注册页完整状态。
class RegisterState {
  const RegisterState({
    this.loading = false,
    this.usernameError,
    this.passwordError,
    this.confirmError,
    this.failureMessage,
    this.validationFailed = false,
    this.succeeded = false,
  });

  final bool loading;
  final String? usernameError;
  final String? passwordError;
  final String? confirmError;
  final String? failureMessage;
  final bool validationFailed;
  final bool succeeded;

  RegisterState copyWith({
    bool? loading,
    String? usernameError,
    String? passwordError,
    String? confirmError,
    String? failureMessage,
    bool? validationFailed,
    bool? succeeded,
    bool clearSucceeded = false,
    bool clearUsernameError = false,
    bool clearPasswordError = false,
    bool clearConfirmError = false,
    bool clearFailure = false,
    bool clearValidationFailed = false,
  }) {
    return RegisterState(
      loading: loading ?? this.loading,
      usernameError: clearUsernameError
          ? null
          : (usernameError ?? this.usernameError),
      passwordError: clearPasswordError
          ? null
          : (passwordError ?? this.passwordError),
      confirmError: clearConfirmError
          ? null
          : (confirmError ?? this.confirmError),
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
