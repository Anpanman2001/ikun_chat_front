import '../../l10n/app_localizations.dart';

/// 为无法直接获取 BuildContext 的基础设施层（网络、通知）提供当前本地化文案。
/// 由 MaterialApp.builder 在每帧刷新。
class AppL10n {
  AppL10n._();

  static AppLocalizations? _current;

  static AppLocalizations? get current => _current;

  static void setCurrent(AppLocalizations value) => _current = value;

  static AppLocalizations get require {
    final value = _current;
    if (value == null) throw StateError('AppL10n 尚未初始化');
    return value;
  }
}
