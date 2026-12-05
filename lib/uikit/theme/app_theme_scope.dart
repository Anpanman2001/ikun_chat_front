import 'package:flutter/material.dart';

import 'app_color_set.dart';
import 'app_font_set.dart';
import 'app_shape_set.dart';
import 'app_theme.dart';
import 'app_typography.dart';

/// 主题作用域：向子树提供当前主题，并提供语义取值入口。
///
/// 借鉴 InheritedWidget 注入方式，但保持实现精简：主题切换由外层
/// ValueNotifier 驱动，本 Widget 只负责分发。
class AppThemeScope extends InheritedWidget {
  const AppThemeScope({
    super.key,
    required this.theme,
    required super.child,
  });

  final AppThemeProviding theme;

  static AppThemeScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppThemeScope>();
    assert(scope != null, 'No AppThemeScope found in context');
    return scope!;
  }

  Color color(AppColorSet set) => theme.color(set);
  AppTypography typography(AppFontSet set) => theme.typography(set);
  double shape(AppShapeSet set) => theme.shape(set);

  @override
  bool updateShouldNotify(AppThemeScope oldWidget) => theme != oldWidget.theme;
}

/// 便捷取值扩展。
extension AppThemeX on BuildContext {
  AppThemeProviding get appTheme => AppThemeScope.of(this).theme;

  Color appColor(AppColorSet set) => appTheme.color(set);
  AppTypography appTypography(AppFontSet set) => appTheme.typography(set);
  double appShape(AppShapeSet set) => appTheme.shape(set);
}
