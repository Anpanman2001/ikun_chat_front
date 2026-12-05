import '../../../core/state/auth_controller.dart';
import '../../../core/state/auth_result.dart';

export '../../../core/state/auth_result.dart';

/// 兼容旧调用的静态门面，实际状态由 [AuthController] 持有并通过 Provider 分发。
class AuthService {
  static AuthController get _controller => AuthController.instance;

  static String? get token => _controller.token;
  static String? get userId => _controller.userId;
  static String? get userName => _controller.userName;
  static String? get nickname => _controller.nickname;
  static String? get avatarUrl => _controller.avatarUrl;

  static void Function()? get onSessionExpired => _controller.onSessionExpired;
  static set onSessionExpired(void Function()? value) =>
      _controller.onSessionExpired = value;

  static Future<void> initialize() => _controller.initialize();

  static Future<bool> loadSession() async {
    await _controller.initialize();
    return _controller.isLoggedIn;
  }

  static Future<void> updateNickname(String nickname) =>
      _controller.updateNickname(nickname);

  static Future<void> updateAvatar(String? avatarUrl) =>
      _controller.updateAvatar(avatarUrl);

  static Future<void> logout() => _controller.logout();

  static Future<void> expireSession({bool notify = true}) =>
      _controller.expireSession(notify: notify);

  static Future<bool> validateSession() => _controller.validateSession();

  static Future<AuthResult> register({
    required String username,
    required String password,
  }) => _controller.register(username: username, password: password);

  static Future<AuthResult> login({
    required String username,
    required String password,
  }) => _controller.login(username: username, password: password);
}
