import 'package:shared_preferences/shared_preferences.dart';

/// 轻量本地键值读取，供跨 feature 的只读数据使用。
abstract final class PreferencesStore {
  static Future<int> readInt(String key, {int fallback = 0}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? fallback;
  }
}
