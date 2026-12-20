import 'package:flutter/foundation.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../core/localization/app_l10n.dart';
import '../../../core/state/auth_controller.dart';
import '../../../core/storage/preferences_store.dart';
import '../../../core/utils/app_logger.dart';
import '../service/profile_repository.dart';

/// 编辑资料页状态：昵称/头像走现有接口，其余字段本地持久化。
class ProfileEditController extends ChangeNotifier {
  ProfileEditController({
    required this.userId,
    required this.userName,
    required AuthController auth,
    ProfileRepository? repository,
  }) : _auth = auth,
       _repository = repository ?? ProfileRepository();

  final String userId;
  final String userName;
  final AuthController _auth;
  final ProfileRepository _repository;

  static const _keyGender = 'profile_edit_gender';
  static const _keyBirthday = 'profile_edit_birthday';
  static const _keyRegion = 'profile_edit_region';
  static const _keySignature = 'profile_edit_signature';
  static const _keyTags = 'profile_edit_tags';

  String _nickname = '';
  String _gender = '';
  String _birthday = '';
  String _region = '';
  String _signature = '';
  List<String> _tags = const [];
  String? _avatarUrl;
  bool _saving = false;
  bool _disposed = false;

  String get nickname => _nickname;
  String get gender => _gender;
  String get birthday => _birthday;
  String get region => _region;
  String get signature => _signature;
  List<String> get tags => _tags;
  String? get avatarUrl => _avatarUrl;
  bool get saving => _saving;

  int get completeness {
    final filled = [
      _nickname,
      _gender,
      _birthday,
      _region,
      _signature,
      _tags.join(),
    ].where((value) => value.trim().isNotEmpty).length;
    return (50 + filled * 5).clamp(0, 100);
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  Future<void> initialize() async {
    final l10n = AppL10n.require;
    _nickname = _auth.nickname ?? userName;
    _avatarUrl = _auth.avatarUrl;
    _gender = await PreferencesStore.readString(_keyGender) ??
        l10n.profileEditGenderMale;
    _birthday = await PreferencesStore.readString(_keyBirthday) ??
        l10n.profileEditBirthdayValue;
    _region = await PreferencesStore.readString(_keyRegion) ??
        l10n.profileEditRegionValue;
    _signature = await PreferencesStore.readString(_keySignature) ??
        l10n.profileEditSignatureValue;
    final storedTags = await PreferencesStore.readStringList(_keyTags);
    _tags = storedTags.isEmpty
        ? [
            l10n.profileEditTagGame,
            l10n.profileEditTagFood,
            l10n.profileEditTagMusic,
          ]
        : storedTags;
    if (!_disposed) notifyListeners();
  }

  void setNickname(String value) {
    _nickname = value.trim();
    notifyListeners();
  }

  void setGender(String value) {
    _gender = value;
    notifyListeners();
  }

  void setBirthday(String value) {
    _birthday = value.trim();
    notifyListeners();
  }

  void setRegion(String value) {
    _region = value.trim();
    notifyListeners();
  }

  void setSignature(String value) {
    _signature = value.trim();
    notifyListeners();
  }

  void toggleTag(String tag) {
    final next = List<String>.from(_tags);
    if (next.contains(tag)) {
      next.remove(tag);
    } else {
      next.add(tag);
    }
    _tags = next;
    notifyListeners();
  }

  Future<bool> save() async {
    _saving = true;
    notifyListeners();
    try {
      if (_nickname != (_auth.nickname ?? userName)) {
        final updated = await _repository.updateNickname(_nickname);
        await _auth.updateNickname(updated);
        _nickname = updated;
      }
      await PreferencesStore.writeString(_keyGender, _gender);
      await PreferencesStore.writeString(_keyBirthday, _birthday);
      await PreferencesStore.writeString(_keyRegion, _region);
      await PreferencesStore.writeString(_keySignature, _signature);
      await PreferencesStore.writeStringList(_keyTags, _tags);
      AnalyticsService.instance.event(AnalyticsEvents.profileEditSave, {
        'completeness': completeness,
      });
      return true;
    } catch (e) {
      AppLogger.error('ProfileEdit', '保存资料失败: $e');
      if (!_disposed) notifyListeners();
      return false;
    } finally {
      _saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> updateAvatar(String? avatarUrl) async {
    try {
      final updated = await _repository.updateAvatar(avatarUrl);
      await _auth.updateAvatar(updated);
      _avatarUrl = updated;
      notifyListeners();
    } catch (e) {
      AppLogger.error('ProfileEdit', '修改头像失败: $e');
    }
  }

  Future<void> uploadAvatar(String filePath) async {
    try {
      final url = await _repository.uploadAvatar(filePath);
      await updateAvatar(url);
    } catch (e) {
      AppLogger.error('ProfileEdit', '上传头像失败: $e');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
