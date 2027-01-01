import 'package:flutter/material.dart';

/// 原始色板：项目自有的色阶定义。
///
/// 设计约定（参考通用设计系统的分层思路，色值均为本项目原创）：
/// - 50~900 为同一色相的明度阶梯，数字越大越深；
/// - 500 为该色相的主色；
/// - Alpha 系列用于叠加层、蒙版与禁用态。
///
/// 业务代码不要直接消费本类，统一通过 [AppColorSet] 语义色取值。
abstract final class AppPalette {
  AppPalette._();

  // ---------- 品牌色：深紫（violet，主色 #6D28D9） ----------
  static const Color brand50 = Color(0xFFF5F3FF);
  static const Color brand100 = Color(0xFFEDE9FE);
  static const Color brand200 = Color(0xFFDDD6FE);
  static const Color brand300 = Color(0xFFC4B5FD);
  static const Color brand400 = Color(0xFFA78BFA);
  static const Color brand500 = Color(0xFF6D28D9);
  static const Color brand600 = Color(0xFF5B21B6);
  static const Color brand700 = Color(0xFF4C1D95);
  static const Color brand800 = Color(0xFF3B0F70);
  static const Color brand900 = Color(0xFF2E1065);

  // ---------- 中性色：冷灰 ----------
  static const Color neutral0 = Color(0xFFFFFFFF);
  static const Color neutral50 = Color(0xFFF7F8FA);
  static const Color neutral100 = Color(0xFFEFF1F4);
  static const Color neutral200 = Color(0xFFE1E5EA);
  static const Color neutral300 = Color(0xFFCBD2DA);
  static const Color neutral400 = Color(0xFF9BA6B4);
  static const Color neutral500 = Color(0xFF6B7686);
  static const Color neutral600 = Color(0xFF4E5867);
  static const Color neutral700 = Color(0xFF384150);
  static const Color neutral800 = Color(0xFF232B38);
  static const Color neutral900 = Color(0xFF131924);
  static const Color neutral1000 = Color(0xFF080B11);

  // ---------- 语义色 ----------
  static const Color success50 = Color(0xFFEAF8EF);
  static const Color success100 = Color(0xFFCDEED8);
  static const Color success300 = Color(0xFF7BD6A0);
  static const Color success500 = Color(0xFF2FBF6B);
  static const Color success700 = Color(0xFF1E8C4C);

  static const Color warning50 = Color(0xFFFFF6E5);
  static const Color warning100 = Color(0xFFFFE8BA);
  static const Color warning300 = Color(0xFFF7C96B);
  static const Color warning500 = Color(0xFFF0A020);
  static const Color warning700 = Color(0xFFB87410);

  static const Color danger50 = Color(0xFFFFF0EF);
  static const Color danger100 = Color(0xFFFFD9D6);
  static const Color danger300 = Color(0xFFF59A92);
  static const Color danger500 = Color(0xFFE5484D);
  static const Color danger700 = Color(0xFFB3262C);

  static const Color info50 = Color(0xFFEEF5FF);
  static const Color info100 = Color(0xFFD6E6FF);
  static const Color info300 = Color(0xFF8FB9F7);
  static const Color info500 = Color(0xFF3B82F6);
  static const Color info700 = Color(0xFF2456B3);

  // ---------- 固定色 ----------
  static const Color gold = Color(0xFFFFD700);
  static const Color brown = Color(0xFF8D6E63);
  static const Color gameNight = Color(0xFF131024);
  static const Color gameNightCard = Color(0xFF221B3D);
  static const Color pink500 = Color(0xFFEC4899);
  static const Color teal600 = Color(0xFF0D9488);
  static const Color brandMid = Color(0xFF8B5CF6);
  static const Color pink400 = Color(0xFFF472B6);
  static const Color teal400 = Color(0xFF2DD4BF);
  static const Color amber400 = Color(0xFFFBBF24);
  static const Color orange400 = Color(0xFFFB923C);
  static const Color orange500 = Color(0xFFF97316);
  static const Color yellowPale = Color(0xFFFFE08A);
  static const Color brownDeep = Color(0xFF7C2D12);
  static const Color onlineGreen = Color(0xFF22C55E);
  static const Color likeRose = Color(0xFFFF5C7C);
  static const Color gameNightBar = Color(0xFF1A1530);
  static const Color gameNightLine = Color(0xFF2D2550);
  static const Color gameTabMuted = Color(0xFF8B84A8);
  static const Color transparent = Color(0x00000000);

  // ---------- Alpha 叠加 ----------
  static Color white(double alpha) =>
      Color(0xFFFFFFFF).withValues(alpha: alpha);
  static Color black(double alpha) =>
      Color(0xFF000000).withValues(alpha: alpha);
  static Color brand(double alpha) => brand500.withValues(alpha: alpha);
}
