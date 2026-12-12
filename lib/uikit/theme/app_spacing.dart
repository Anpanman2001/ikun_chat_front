/// 统一间距，替代散落的 8/12/16/24 魔法数字。
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// 表单内容最大宽度，避免宽屏下输入区域被拉得过长。
  static const double formMaxWidth = 480;
}
