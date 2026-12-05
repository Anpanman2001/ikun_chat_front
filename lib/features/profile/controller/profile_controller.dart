import 'package:flutter/foundation.dart';

import '../../../config.dart';
import '../../../models/user_model.dart';
import '../../auth/service/auth_service.dart';
import '../../chat/service/chat_service.dart';

/// 个人资料页状态与数据操作；弹窗、图片选择器等 UI 交互留在 view。
class ProfileController extends ChangeNotifier {
  ProfileController({required this.userName});

  final String userName;
  UserModel? _profile;
  bool _loading = true;
  bool _loggingOut = false;
  String? _error;
  bool _disposed = false;

  void Function(String message)? onNotice;
  void Function(String message)? onError;

  UserModel? get profile => _profile;
  bool get loading => _loading;
  bool get loggingOut => _loggingOut;
  String? get error => _error;
  static String get baseUrl => AppConfig.serverUrl;

  Future<void> initialize() => loadProfile();

  Future<void> loadProfile() async {
    _loading = true;
    _notify();
    try {
      _profile = await ChatService.getUserProfile();
      _error = null;
    } catch (e) {
      debugPrint('加载资料失败: $e');
      _error = '加载失败，下拉刷新重试';
    } finally {
      _loading = false;
      _notify();
    }
  }

  Future<void> updateNickname(String nickname) async {
    try {
      final updated = await ChatService.updateNickname(nickname);
      await AuthService.updateNickname(updated);
      _replaceProfile((current) => current.copyWith(nickname: updated));
      onNotice?.call('昵称修改成功');
      _notify();
    } catch (e) {
      onError?.call('修改失败: $e');
    }
  }

  Future<void> updateAvatar(String? avatarUrl) async {
    try {
      final updated = await ChatService.updateAvatar(avatarUrl);
      await AuthService.updateAvatar(updated);
      _replaceProfile((current) => current.copyWith(avatarUrl: updated));
      onNotice?.call('头像修改成功');
      _notify();
    } catch (e) {
      debugPrint('[头像] 更新失败: $e');
      onError?.call('修改失败: $e');
    }
  }

  Future<void> uploadAvatar(String filePath) async {
    try {
      final result = await ChatService.uploadImage(filePath);
      await updateAvatar('$baseUrl${result['image_url']}');
    } catch (e, stack) {
      debugPrint('[头像] 上传失败: $e');
      debugPrint('[头像] 堆栈: $stack');
      onError?.call('上传失败: $e');
    }
  }

  Future<void> logout() async {
    _loggingOut = true;
    _notify();
    await AuthService.logout();
  }

  void _replaceProfile(UserModel Function(UserModel current) update) {
    final current = _profile;
    if (current == null) return;
    _profile = update(current);
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
