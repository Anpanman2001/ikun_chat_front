import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/user_model.dart';
import '../analytics/analytics_service.dart';
import '../network/api_client.dart';
import '../storage/secure_token_store.dart';
import 'auth_result.dart';

/// 全局登录态：网络层鉴权、本地持久化与跨页面通知集中在此。
class AuthController extends ChangeNotifier {
  AuthController({ApiClient? apiClient, SecureTokenStore? tokenStore})
    : _api = apiClient ?? ApiClient.instance,
      _tokenStore = tokenStore ?? SecureTokenStore.flutter() {
    _api.authState.onUnauthorized = _handleUnauthorized;
  }

  static final AuthController instance = AuthController._();

  AuthController._()
    : _api = ApiClient.instance,
      _tokenStore = SecureTokenStore.flutter() {
    _api.authState.onUnauthorized = _handleUnauthorized;
  }

  static const _keyToken = 'auth_token';
  static const _keyUserId = 'user_id';
  static const _keyUserName = 'user_name';
  static const _keyNickname = 'user_nickname';
  static const _keyAvatar = 'user_avatar';

  final ApiClient _api;
  final SecureTokenStore _tokenStore;

  String? _token;
  String? _userId;
  String? _userName;
  String? _nickname;
  String? _avatarUrl;
  bool _sessionExpiryHandled = false;

  void Function()? onSessionExpired;

  String? get token => _token;
  String? get userId => _userId;
  String? get userName => _userName;
  String? get nickname => _nickname ?? _userName;
  String? get avatarUrl => _avatarUrl;
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _token = await _tokenStore.read();
    final legacyToken = prefs.getString(_keyToken);
    if (_token == null && legacyToken != null) {
      await _tokenStore.write(legacyToken);
      await prefs.remove(_keyToken);
      _token = legacyToken;
    }
    _userId = prefs.getString(_keyUserId);
    _userName = prefs.getString(_keyUserName);
    _nickname = prefs.getString(_keyNickname);
    _avatarUrl = prefs.getString(_keyAvatar);
    _api.authState.token = _token;
    notifyListeners();
  }

  Future<void> _persist({
    required String token,
    required String userId,
    required String userName,
    required String nickname,
    String? avatarUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await _tokenStore.write(token);
    await prefs.remove(_keyToken);
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserName, userName);
    await prefs.setString(_keyNickname, nickname);
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      await prefs.setString(_keyAvatar, avatarUrl);
    } else {
      await prefs.remove(_keyAvatar);
    }
    _token = token;
    _userId = userId;
    _userName = userName;
    _nickname = nickname;
    _avatarUrl = avatarUrl;
    _sessionExpiryHandled = false;
    _api.authState.token = token;
    notifyListeners();
  }

  Future<void> updateNickname(String nickname) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNickname, nickname);
    _nickname = nickname;
    notifyListeners();
  }

  Future<void> updateAvatar(String? avatarUrl) async {
    final prefs = await SharedPreferences.getInstance();
    if (avatarUrl != null && avatarUrl.isNotEmpty) {
      await prefs.setString(_keyAvatar, avatarUrl);
    } else {
      await prefs.remove(_keyAvatar);
    }
    _avatarUrl = avatarUrl;
    notifyListeners();
  }

  Future<void> logout() async {
    await _clear();
    _sessionExpiryHandled = false;
    notifyListeners();
  }

  void _handleUnauthorized() => expireSession();

  Future<void> expireSession({bool notify = true}) async {
    if (_sessionExpiryHandled) return;
    _sessionExpiryHandled = true;
    await _clear();
    notifyListeners();
    if (notify) onSessionExpired?.call();
  }

  Future<void> _clear() async {
    await _tokenStore.delete();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    for (final key in [_keyUserId, _keyUserName, _keyNickname, _keyAvatar]) {
      await prefs.remove(key);
    }
    _token = null;
    _userId = null;
    _userName = null;
    _nickname = null;
    _avatarUrl = null;
    _api.authState.token = null;
    // 登出/会话过期时解除埋点账号绑定，避免后续事件归因到已登出用户。
    AnalyticsService.instance.setUser(null);
  }

  Future<bool> validateSession() async {
    if (!isLoggedIn) return false;
    final result = await _api.get<Map<String, dynamic>>(
      '/api/user/profile',
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
      notifyUnauthorized: false,
    );
    return result.when(
      success: (_) async => true,
      failure: (statusCode, _) async {
        if (statusCode == 401 || statusCode == 403) {
          await expireSession(notify: false);
          return false;
        }
        return true;
      },
    );
  }

  Future<AuthResult> register({
    required String username,
    required String password,
  }) => _authenticate('/api/register', username, password);

  Future<AuthResult> login({
    required String username,
    required String password,
  }) => _authenticate('/api/login', username, password);

  Future<AuthResult> _authenticate(
    String path,
    String username,
    String password,
  ) async {
    final result = await _api.post<Map<String, dynamic>>(
      path,
      auth: false,
      fromJson: (json) => Map<String, dynamic>.from(json as Map),
      data: {'username': username, 'password': password},
    );
    return result.when(
      success: (json) async {
        final user = UserModel.fromJson(
          Map<String, dynamic>.from(json['user'] as Map),
        );
        await _persist(
          token: json['token'] as String,
          userId: user.id,
          userName: user.username,
          nickname: user.nickname,
          avatarUrl: user.avatarUrl,
        );
        return AuthResult.success();
      },
      failure: (statusCode, message) async => AuthResult.failure(
        message,
        code: statusCode?.toString() ?? 'network',
      ),
    );
  }
}
