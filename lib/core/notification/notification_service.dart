import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../localization/app_l10n.dart';
import '../utils/app_logger.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    final l10n = AppL10n.require;
    final channel = AndroidNotificationChannel(
      'chat_messages',
      l10n.notificationChannelName,
      description: l10n.notificationChannelDesc,
      importance: Importance.high,
    );

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(channel);
    final granted = await android?.requestNotificationsPermission();
    if (granted == false) {
      AppLogger.debug('Notification', '用户拒绝通知权限，本地通知将不可用');
    }

    _initialized = true;
  }

  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;

    final l10n = AppL10n.require;
    final androidDetails = AndroidNotificationDetails(
      'chat_messages',
      l10n.notificationChannelName,
      channelDescription: l10n.notificationChannelDesc,
      importance: Importance.high,
      priority: Priority.high,
    );
    final details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch.remainder(
        _Constants.notificationIdModulo,
      ),
      title,
      body,
      details,
    );
  }
}

abstract class _Constants {
  static const int notificationIdModulo = 100000;
}
