import '../../../core/state/auth_controller.dart';
import '../../../core/state/auth_result.dart';

export '../../../core/state/auth_result.dart';

/// 认证页数据入口：面向 feature 的登录/注册 API，底层复用全局会话状态。
class AuthRepository {
  AuthRepository({AuthController? auth})
    : _auth = auth ?? AuthController.instance;

  final AuthController _auth;

  String? get userId => _auth.userId;
  String? get userName => _auth.userName;

  Future<AuthResult> login({
    required String username,
    required String password,
  }) =>
      _auth.login(username: username, password: password);

  Future<AuthResult> register({
    required String username,
    required String password,
  }) =>
      _auth.register(username: username, password: password);
}
