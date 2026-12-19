import 'package:shared_preferences/shared_preferences.dart';

/// 轻量本地键值读取，供跨 feature 的只读数据使用。
abstract final class PreferencesStore {
  static Future<int> readInt(String key, {int fallback = 0}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? fallback;
  }

  static Future<String?> readString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<void> writeString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<bool> readBool(String key, {bool fallback = false}) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key) ?? fallback;
  }

  static Future<void> writeBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  static Future<List<String>> readStringList(
    String key, {
    List<String> fallback = const [],
  }) async {
    final prefs = await SharedPreferences.getInstance();
    return List<String>.from(prefs.getStringList(key) ?? fallback);
  }

  static Future<void> writeStringList(String key, List<String> value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, List<String>.from(value));
  }
}
