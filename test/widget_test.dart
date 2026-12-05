import 'package:chatfront/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('默认服务端地址不为空', () {
    expect(AppConfig.baseUrl, isNotEmpty);
    expect(AppConfig.serverUrl, AppConfig.baseUrl);
  });
}
