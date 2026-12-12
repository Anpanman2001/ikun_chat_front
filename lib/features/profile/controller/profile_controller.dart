import 'package:flutter/foundation.dart';
import 'package:forui/forui.dart';

import '../../../core/localization/app_l10n.dart';
import '../../../core/state/auth_controller.dart';
import '../../../core/storage/preferences_store.dart';
import '../../../core/utils/app_logger.dart';
import '../model/profile_state.dart';
import '../service/notification_repository.dart';
import '../service/profile_repository.dart';
import '../service/profile_stats_repository.dart';
import '../widget/profile_header.dart';
import '../widget/profile_row.dart';

/// 资料页 Controller：持有 State、调用 Repository、向 view 输出 ViewModel。
class ProfileController extends ChangeNotifier {
  ProfileController({
    required this.userName,
    required String sessionUserId,
    AuthController? auth,
    ProfileRepository? repository,
    ProfileStatsRepository? statsRepository,
    NotificationRepository? notificationRepository,
    required Future<void> Function(String nickname) syncNickname,
    required Future<void> Function(String? avatarUrl) syncAvatar,
    required Future<void> Function() logoutAction,
  }) : _sessionUserId = sessionUserId,
       _auth = auth ?? AuthController.instance,
       _repository = repository ?? ProfileRepository(),
       _statsRepository = statsRepository ?? ProfileStatsRepository(),
       _notificationRepository =
           notificationRepository ?? NotificationRepository(),
       _syncNickname = syncNickname,
       _syncAvatar = syncAvatar,
       _logout = logoutAction;

  static const String _bestScoreKey = 'game_best_score';

  final String userName;
  final String _sessionUserId;
  final AuthController _auth;
  final ProfileRepository _repository;
  final ProfileStatsRepository _statsRepository;
  final NotificationRepository _notificationRepository;
  final Future<void> Function(String nickname) _syncNickname;
  final Future<void> Function(String? avatarUrl) _syncAvatar;
  final Future<void> Function() _logout;

  ProfileState _state = const ProfileState();
  ProfileState get state => _state;

  bool _disposed = false;

  bool get _sessionMatches => _auth.userId == _sessionUserId;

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

  int get achievementLevel => (_state.bestScore ~/ 100) + 1;

  double get achievementProgress =>
      ((_state.bestScore % 100) / 100).clamp(0.0, 1.0);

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

  Future<void> initialize() async {
    await loadProfile();
    await _loadStats();
    await _loadBestScore();
    await _loadNotifications();
  }

  Future<void> refreshAll() => initialize();

  Future<void> _loadStats() async {
    try {
      final stats = await _statsRepository.fetchStats();
      if (_disposed) return;
      _state = _state.copyWith(bestScore: stats.bestScore, rank: stats.rank);
      notifyListeners();
    } catch (e) {
      AppLogger.error('Profile', '加载用户统计失败: $e');
    }
  }

  Future<void> _loadNotifications() async {
    try {
      final notifications = await _notificationRepository.fetchNotifications();
      if (_disposed) return;
      _state = _state.copyWith(
        unreadNotifications: notifications.where((n) => !n.read).length,
      );
      notifyListeners();
    } catch (e) {
      AppLogger.error('Profile', '加载通知失败: $e');
    }
  }

  Future<void> _loadBestScore() async {
    final best = await PreferencesStore.readInt(_bestScoreKey);
    if (_disposed || _state.bestScore > 0) return;
    _state = _state.copyWith(bestScore: best);
    notifyListeners();
  }

  Future<void> loadProfile() async {
    _state = _state.copyWith(loading: true, clearError: true);
    notifyListeners();
    try {
      final profile = await _repository.fetchProfile();
      if (_disposed) return;
      _state = _state.copyWith(profile: profile, loading: false);
    } catch (e) {
      AppLogger.error('Profile', '加载资料失败: $e');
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
      if (_disposed || !_sessionMatches) return;
      await _syncNickname(updated);
      if (_disposed || !_sessionMatches) return;
      final current = _state.profile;
      _state = _state.copyWith(
        profile: current?.copyWith(nickname: updated),
        notice: AppL10n.require.profileNicknameUpdated,
      );
      notifyListeners();
    } catch (e) {
      AppLogger.error('Profile', '修改昵称失败: $e');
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
      if (_disposed || !_sessionMatches) return;
      await _syncAvatar(updated);
      if (_disposed || !_sessionMatches) return;
      final current = _state.profile;
      _state = _state.copyWith(
        profile: current?.copyWith(avatarUrl: updated),
        notice: AppL10n.require.profileAvatarUpdated,
      );
      notifyListeners();
    } catch (e) {
      AppLogger.error('Profile', '修改头像失败: $e');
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
      AppLogger.error('Profile', '上传头像失败: $e');
      AppLogger.error('Profile', '堆栈: $stack');
      if (_disposed) return;
      _state = _state.copyWith(
        actionError: AppL10n.require.profileUploadFailedDetail('$e'),
      );
      notifyListeners();
    }
  }

  Future<bool> logout() async {
    if (_disposed || !_sessionMatches) return false;
    _state = _state.copyWith(loggingOut: true);
    notifyListeners();
    try {
      await _logout();
      return true;
    } catch (e) {
      AppLogger.error('Profile', '退出登录失败: $e');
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
