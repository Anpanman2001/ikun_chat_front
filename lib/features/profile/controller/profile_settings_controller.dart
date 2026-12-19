import 'package:flutter/foundation.dart';

import 'package:chatfront/features/profile/service/profile_settings_repository.dart';
import 'package:chatfront/uikit/theme/app_theme_controller.dart';

class ProfileSettingsController extends ChangeNotifier {
  ProfileSettingsController({
    required this.themeController,
    ProfileSettingsRepository? repository,
  }) : _repository = repository ?? ProfileSettingsRepository();

  final AppThemeController themeController;
  final ProfileSettingsRepository _repository;

  bool _notificationsEnabled = true;
  bool _loggingOut = false;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get loggingOut => _loggingOut;

  Future<void> initialize() async {
    _notificationsEnabled = await _repository.readNotificationsEnabled();
    notifyListeners();
  }

  void setDarkMode(bool value) => themeController.setDarkMode(value);

  Future<void> setNotifications(bool value) async {
    _notificationsEnabled = value;
    await _repository.writeNotificationsEnabled(value);
    notifyListeners();
  }

  Future<void> logout() async {
    if (_loggingOut) return;
    _loggingOut = true;
    notifyListeners();
    try {
      await _repository.logout();
    } finally {
      _loggingOut = false;
      notifyListeners();
    }
  }
}
