import 'package:chatfront/core/config/app_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('默认服务端地址不为空', () {
    expect(AppConfig.baseUrl, isNotEmpty);
    expect(AppConfig.serverUrl, AppConfig.baseUrl);
  });

  test('Android 默认使用 10.0.2.2，其余平台默认 localhost', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(AppConfig.baseUrl, 'http://10.0.2.2:3000');

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(AppConfig.baseUrl, 'http://localhost:3000');

    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(AppConfig.baseUrl, 'http://localhost:3000');
  });
}
