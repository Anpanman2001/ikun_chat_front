import 'package:flutter/foundation.dart';
import 'package:forui/forui.dart';

import '../../../core/localization/app_l10n.dart';
import '../../auth/service/auth_service.dart';
import '../model/profile_state.dart';
import '../service/profile_repository.dart';
import '../widget/profile_header.dart';
import '../widget/profile_row.dart';

/// 资料页 Controller：持有 State、调用 Repository、向 view 输出 ViewModel。
class ProfileController extends ChangeNotifier {
  ProfileController({
    required this.userName,
    ProfileRepository? repository,
    Future<void> Function(String nickname)? syncNickname,
    Future<void> Function(String? avatarUrl)? syncAvatar,
    Future<void> Function()? logoutAction,
  })  : _repository = repository ?? ProfileRepository(),
        _syncNickname = syncNickname ?? AuthService.updateNickname,
        _syncAvatar = syncAvatar ?? AuthService.updateAvatar,
        _logout = logoutAction ?? AuthService.logout;

  final String userName;
  final ProfileRepository _repository;
  final Future<void> Function(String nickname) _syncNickname;
  final Future<void> Function(String? avatarUrl) _syncAvatar;
  final Future<void> Function() _logout;

  ProfileState _state = const ProfileState();
  ProfileState get state => _state;

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // ViewModel：把 model 转换成 widget 可直接消费的数据
  // ---------------------------------------------------------------------------

  ProfileHeaderData get headerData {
    final l10n = AppL10n.require;
    return ProfileHeaderData(
      avatarUrl: _state.profile?.avatarUrl,
      userName: _state.profile?.nickname ?? userName,
      hint: l10n.profileAvatarHint,
    );
  }

  List<ProfileRowData> get rows {
    final l10n = AppL10n.require;
    return [
      ProfileRowData(
        kind: ProfileRowKind.nickname,
        icon: FIcons.idCard,
        label: l10n.profileNicknameLabel,
        value: _state.profile?.nickname ?? '',
        showChevron: true,
      ),
      ProfileRowData(
        kind: ProfileRowKind.username,
        icon: FIcons.user,
        label: l10n.profileUsernameLabel,
        value: _state.profile?.username ?? userName,
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  Future<void> initialize() => loadProfile();

  Future<void> loadProfile() async {
    _state = _state.copyWith(loading: true, clearError: true);
    notifyListeners();
    try {
      final profile = await _repository.fetchProfile();
      if (_disposed) return;
      _state = _state.copyWith(profile: profile, loading: false);
    } catch (e) {
      debugPrint('加载资料失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(
        loading: false,
        errorMessage: AppL10n.require.profileLoadError,
      );
    }
    notifyListeners();
  }

  Future<void> updateNickname(String nickname) async {
    try {
      final updated = await _repository.updateNickname(nickname);
      await _syncNickname(updated);
      if (_disposed) return;
      final current = _state.profile;
      _state = _state.copyWith(
        profile: current?.copyWith(nickname: updated),
        notice: AppL10n.require.profileNicknameUpdated,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('修改昵称失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: AppL10n.require.profileUpdateFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  Future<void> updateAvatar(String? avatarUrl) async {
    try {
      final updated = await _repository.updateAvatar(avatarUrl);
      await _syncAvatar(updated);
      if (_disposed) return;
      final current = _state.profile;
      _state = _state.copyWith(
        profile: current?.copyWith(avatarUrl: updated),
        notice: AppL10n.require.profileAvatarUpdated,
      );
      notifyListeners();
    } catch (e) {
      debugPrint('修改头像失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: AppL10n.require.profileUpdateFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  Future<void> uploadAvatar(String filePath) async {
    try {
      final url = await _repository.uploadAvatar(filePath);
      await updateAvatar(url);
    } catch (e, stack) {
      debugPrint('上传头像失败: $e');
      debugPrint('堆栈: $stack');
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: AppL10n.require.profileUploadFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    _state = _state.copyWith(loggingOut: true);
    notifyListeners();
    try {
      await _logout();
      return true;
    } catch (e) {
      debugPrint('退出登录失败: $e');
      if (!_disposed) {
        _state = _state.copyWith(
          actionError: AppL10n.require.profileUpdateFailedDetail('$e'),
        );
        notifyListeners();
      }
      return false;
    } finally {
      if (!_disposed) {
        _state = _state.copyWith(loggingOut: false);
        notifyListeners();
      }
    }
  }

  void clearNotice() => _state = _state.copyWith(clearNotice: true);
  void clearActionError() => _state = _state.copyWith(clearActionError: true);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
