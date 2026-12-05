import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../model/shell_state.dart';
import '../widget/shell_navigation.dart';

/// 主页 Shell Controller：持有 State、输出导航 ViewModel。
class ShellController extends ChangeNotifier {
  ShellController({int initialIndex = 0})
    : _state = ShellState(currentIndex: initialIndex);

  bool _disposed = false;
  ShellState _state;
  ShellState get state => _state;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  ShellNavigationData get navigationData => ShellNavigationData(
    index: _state.currentIndex,
    items: const [
      ShellNavigationItemData(icon: FIcons.messagesSquare, label: '聊天'),
      ShellNavigationItemData(icon: FIcons.gamepad2, label: '游戏'),
      ShellNavigationItemData(icon: Icons.card_giftcard, label: '福利'),
      ShellNavigationItemData(icon: FIcons.user, label: '我的'),
    ],
  );

  void changeTab(int index) {
    if (index == _state.currentIndex || index < 0 || index > 3) return;
    _state = _state.copyWith(currentIndex: index);
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
