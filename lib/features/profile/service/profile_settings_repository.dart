import 'package:chatfront/core/state/auth_controller.dart';
import 'package:chatfront/core/storage/preferences_store.dart';

class ProfileSettingsRepository {
  ProfileSettingsRepository({AuthController? authController})
      : _auth = authController ?? AuthController.instance;

  static const _notificationsKey = 'profile_notifications_enabled';

  final AuthController _auth;

  Future<bool> readNotificationsEnabled() {
    return PreferencesStore.readBool(_notificationsKey, fallback: true);
  }

  Future<void> writeNotificationsEnabled(bool value) {
    return PreferencesStore.writeBool(_notificationsKey, value);
  }

  Future<void> logout() => _auth.logout();
}
