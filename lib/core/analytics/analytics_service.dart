import 'package:flutter/widgets.dart';
import 'package:rangers_applog_flutter_plugin/autotrack.dart';
import 'package:rangers_applog_flutter_plugin/rangers_applog_flutter_plugin.dart';

import '../config/app_config.dart';
import '../utils/app_logger.dart';

/// 火山引擎增长分析埋点门面。
///
/// 未配置 [AppConfig.analyticsAppId] 时全部方法安全空转，
/// 因此本地开发/测试无需 SDK 凭据也不会崩溃。
class AnalyticsService {
  AnalyticsService._();

  static final AnalyticsService instance = AnalyticsService._();

  bool _initialized = false;
  bool get enabled => _initialized;

  // 缓存可变列表：插件的 wrap 会 insert，且避免重建时重复创建 observer。
  final List<NavigatorObserver> _navigatorObservers = [];

  void initialize() {
    if (_initialized) return;
    final appId = AppConfig.analyticsAppId;
    if (appId.isEmpty) {
      AppLogger.debug('Analytics', 'VOLC_APP_ID 未配置，埋点未启用');
      return;
    }

    try {
      final host = AppConfig.analyticsHost.isEmpty
          ? null
          : AppConfig.analyticsHost;
      RangersApplogFlutterPlugin.initRangersAppLog(
        appId,
        AppConfig.analyticsChannel,
        false,
        true,
        AppConfig.analyticsDebug,
        host,
      );
      RangersApplogAutoTrack()
          .enablePageView()
          .enablePageLeave()
          .enableClick()
          .enable();
      // wrap 会就地 insert(0, ...)，必须传入可变的缓存列表，不能传 const []。
      RangersApplogNavigationObserver.wrap(_navigatorObservers);
      _initialized = true;
      AppLogger.debug('Analytics', '埋点已启用 appId=$appId');
    } catch (e) {
      AppLogger.error('Analytics', '埋点初始化失败', e);
    }
  }

  /// 登录成功后绑定业务账号 ID；登出传 null。
  void setUser(String? userId) {
    if (!_initialized) return;
    RangersApplogFlutterPlugin.setUserUniqueId(userId);
  }

  /// 上报自定义事件。
  void event(String name, [Map<String, dynamic>? params]) {
    if (!_initialized) return;
    RangersApplogFlutterPlugin.onEventV3(name, params);
  }

  /// 设置用户属性（覆盖）。
  void setUserProperties(Map<String, dynamic> properties) {
    if (!_initialized) return;
    RangersApplogFlutterPlugin.profileSet(properties);
  }

  /// 设置事件公共属性，随每次上报携带。
  void setCommonProperties(Map<String, dynamic> properties) {
    if (!_initialized) return;
    RangersApplogFlutterPlugin.setHeaderInfo(properties);
  }

  /// 供 MaterialApp 使用的全埋点导航观察者。
  List<NavigatorObserver> get navigatorObservers =>
      _initialized ? _navigatorObservers : const [];
}
