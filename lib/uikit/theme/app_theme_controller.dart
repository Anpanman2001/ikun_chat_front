import 'package:flutter/foundation.dart';

import 'app_theme.dart';

/// 主题控制器：管理亮/暗模式，供外层驱动 [AppThemeScope]。
class AppThemeController extends ChangeNotifier {
  AppThemeController({bool darkMode = false}) : _darkMode = darkMode;

  bool _darkMode;
  bool _disposed = false;

  bool get darkMode => _darkMode;
  AppThemeProviding get theme =>
      _darkMode ? const AppDarkTheme() : const AppLightTheme();

  void toggleDarkMode() => setDarkMode(!_darkMode);

  void setDarkMode(bool value) {
    if (value == _darkMode) return;
    _darkMode = value;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
