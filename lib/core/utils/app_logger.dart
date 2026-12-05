import 'package:flutter/foundation.dart';

/// 带标签的日志工具，统一替代散落的 debugPrint。
class AppLogger {
  const AppLogger._();

  static void debug(String tag, Object? message) {
    if (kDebugMode) debugPrint('[$tag] $message');
  }

  static void error(String tag, Object? message, [Object? error]) {
    debugPrint('[$tag] ERROR: $message${error == null ? '' : ' | $error'}');
  }
}
