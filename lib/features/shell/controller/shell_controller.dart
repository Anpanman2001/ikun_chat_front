import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../../core/localization/app_l10n.dart';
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

  ShellNavigationData get navigationData {
    final l10n = AppL10n.require;
    return ShellNavigationData(
      index: _state.currentIndex,
      items: [
        ShellNavigationItemData(
          icon: FIcons.messagesSquare,
          label: l10n.tabChat,
        ),
        ShellNavigationItemData(icon: FIcons.gamepad2, label: l10n.tabGame),
        ShellNavigationItemData(
          icon: Icons.play_circle_outline,
          label: l10n.tabVideo,
        ),
        ShellNavigationItemData(icon: FIcons.user, label: l10n.tabProfile),
      ],
    );
  }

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
