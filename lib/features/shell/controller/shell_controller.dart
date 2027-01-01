import 'package:flutter/material.dart';

import '../../../core/analytics/analytics_events.dart';
import '../../../core/analytics/analytics_service.dart';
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
          icon: Icons.chat_bubble_outline_rounded,
          label: l10n.tabChat,
        ),
        ShellNavigationItemData(
          icon: Icons.sports_esports_outlined,
          label: l10n.tabGame,
        ),
        ShellNavigationItemData(
          icon: Icons.videocam_outlined,
          label: l10n.tabVideo,
        ),
        ShellNavigationItemData(
          icon: Icons.person_outline_rounded,
          label: l10n.tabProfile,
        ),
      ],
    );
  }

  void changeTab(int index) {
    if (index == _state.currentIndex || index < 0 || index > 3) return;
    _state = _state.copyWith(currentIndex: index);
    AnalyticsService.instance.event(AnalyticsEvents.tabSwitch, {
      'tab': const ['chat', 'game', 'video', 'profile'][index],
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
