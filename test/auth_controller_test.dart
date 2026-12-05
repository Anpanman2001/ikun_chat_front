import 'package:chatfront/core/network/api_client.dart';
import 'package:chatfront/core/state/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('从本地缓存恢复登录态', () async {
    SharedPreferences.setMockInitialValues({
      'auth_token': 'test-token',
      'user_id': '7',
      'user_name': 'tester',
      'user_nickname': '昵称',
    });

    final controller = AuthController(apiClient: ApiClient.instance);
    await controller.initialize();

    expect(controller.isLoggedIn, isTrue);
    expect(controller.token, 'test-token');
    expect(controller.userId, '7');
    expect(controller.nickname, '昵称');
    expect(ApiClient.instance.authState.token, 'test-token');
  });

  test('未登录时状态为空', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = AuthController(apiClient: ApiClient.instance);
    await controller.initialize();

    expect(controller.isLoggedIn, isFalse);
    expect(controller.token, isNull);
  });
}
