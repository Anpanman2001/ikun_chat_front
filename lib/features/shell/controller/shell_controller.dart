import 'package:flutter/foundation.dart';

/// 主页 Shell 状态：当前选中的底部导航项。
class ShellController extends ChangeNotifier {
  ShellController({int initialIndex = 0}) : _currentIndex = initialIndex;

  int _currentIndex;
  bool _disposed = false;

  int get currentIndex => _currentIndex;

  void changeTab(int index) {
    if (index == _currentIndex || index < 0 || index > 3) return;
    _currentIndex = index;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
