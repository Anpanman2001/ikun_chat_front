import 'package:flutter/foundation.dart';
import 'package:forui/forui.dart';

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

  ProfileHeaderData get headerData => ProfileHeaderData(
    avatarUrl: _state.profile?.avatarUrl,
    userName: _state.profile?.nickname ?? userName,
    hint: '点击修改头像，长按旋转',
  );

  List<ProfileRowData> get rows => [
    ProfileRowData(
      kind: ProfileRowKind.nickname,
      icon: FIcons.idCard,
      label: '昵称',
      value: _state.profile?.nickname ?? '',
      showChevron: true,
    ),
    ProfileRowData(
      kind: ProfileRowKind.username,
      icon: FIcons.user,
      label: '账号',
      value: _state.profile?.username ?? userName,
    ),
  ];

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
        errorMessage: '加载失败，下拉刷新重试',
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
        notice: '昵称修改成功',
      );
      notifyListeners();
    } catch (e) {
      debugPrint('修改昵称失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(actionError: '修改失败: $e');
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
        notice: '头像修改成功',
      );
      notifyListeners();
    } catch (e) {
      debugPrint('修改头像失败: $e');
      if (_disposed) return;
      _state = _state.copyWith(actionError: '修改失败: $e');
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
      _state = _state.copyWith(actionError: '上传失败: $e');
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _state = _state.copyWith(loggingOut: true);
    notifyListeners();
    try {
      await _logout();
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
