import 'package:chatfront/core/network/api_client.dart';
import 'package:chatfront/core/network/auth_state.dart';
import 'package:chatfront/core/state/auth_controller.dart';
import 'package:chatfront/core/storage/secure_token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemorySecureTokenStore extends SecureTokenStore {
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String token) async => value = token;

  @override
  Future<void> delete() async => value = null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('从安全存储恢复登录态', () async {
    SharedPreferences.setMockInitialValues({
      'user_id': '7',
      'user_name': 'tester',
      'user_nickname': '昵称',
    });
    final store = MemorySecureTokenStore()..value = 'test-token';
    final api = ApiClient(authState: AuthState());
    final controller = AuthController(apiClient: api, tokenStore: store);

    await controller.initialize();

    expect(controller.isLoggedIn, isTrue);
    expect(controller.token, 'test-token');
    expect(controller.userId, '7');
    expect(controller.nickname, '昵称');
    expect(api.authState.token, 'test-token');
  });

  test('旧明文令牌迁移到安全存储并清除原值', () async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'legacy-token',
      'user_id': '7',
      'user_name': 'tester',
    });
    final store = MemorySecureTokenStore();
    final controller = AuthController(
      apiClient: ApiClient(authState: AuthState()),
      tokenStore: store,
    );

    await controller.initialize();

    expect(controller.token, 'legacy-token');
    expect(store.value, 'legacy-token');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('auth_token'), isNull);
  });

  test('未登录时状态为空', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AuthController(
      apiClient: ApiClient(authState: AuthState()),
      tokenStore: MemorySecureTokenStore(),
    );

    await controller.initialize();

    expect(controller.isLoggedIn, isFalse);
    expect(controller.token, isNull);
  });
}
