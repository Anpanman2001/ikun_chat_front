import 'package:flutter/material.dart';

import 'app_palette.dart';

/// 旧版语义色门面，保留原有调用点。
///
/// 新代码请优先使用 [AppColorSet] + `context.appColor(...)`，
/// 以便主题切换时自动适配亮/暗模式。
class AppColors {
  const AppColors._();

  static const Color brand = AppPalette.brand500;
  static const Color brandDark = AppPalette.brand700;
  static const Color gold = AppPalette.gold;
  static const Color success = AppPalette.success500;
  static const Color danger = AppPalette.danger500;
  static const Color darkBackground = AppPalette.neutral900;
}
