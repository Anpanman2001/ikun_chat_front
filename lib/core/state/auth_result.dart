class AuthResult {
  final bool isSuccess;
  final String? errorMessage;

  /// 稳定的错误码（HTTP 状态码或 network），供埋点使用，不含用户可见文案。
  final String? code;

  AuthResult._({required this.isSuccess, this.errorMessage, this.code});

  factory AuthResult.success() => AuthResult._(isSuccess: true);

  factory AuthResult.failure(String error, {String? code}) =>
      AuthResult._(isSuccess: false, errorMessage: error, code: code);
}
