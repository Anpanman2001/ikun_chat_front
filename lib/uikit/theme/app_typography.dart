import 'package:flutter/material.dart';

/// 排版值对象：把字号、行高、字重、字间距封装为一个整体。
///
/// 借鉴「排版作为一等公民」的设计思路，但不使用任何专有字体资源，
/// 统一采用系统默认字体族。
class AppTypography {
  const AppTypography._({
    required this.fontSize,
    required this.height,
    required this.fontWeight,
    required this.letterSpacing,
    this.fontFamily,
  });

  final double fontSize;
  final double height;
  final FontWeight fontWeight;
  final double letterSpacing;
  final String? fontFamily;

  /// Flutter 的 TextStyle.height 是字号倍数，这里把像素行高换算为倍数。
  TextStyle get textStyle => TextStyle(
    fontSize: fontSize,
    height: fontSize > 0 ? height / fontSize : null,
    fontWeight: fontWeight,
    letterSpacing: letterSpacing,
    fontFamily: fontFamily,
  );

  AppTypography copyWith({
    double? fontSize,
    double? height,
    FontWeight? fontWeight,
    double? letterSpacing,
    String? fontFamily,
  }) {
    return AppTypography._(
      fontSize: fontSize ?? this.fontSize,
      height: height ?? this.height,
      fontWeight: fontWeight ?? this.fontWeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  static AppTypography of({
    required double fontSize,
    required double height,
    FontWeight fontWeight = FontWeight.normal,
    double letterSpacing = 0,
    String? fontFamily,
  }) {
    return AppTypography._(
      fontSize: fontSize,
      height: height,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      fontFamily: fontFamily,
    );
  }

  /// 兼容旧版：仅取字号的场景。
  static const double caption = 12;
  static const double body = 14;
  static const double subtitle = 16;
  static const double title = 20;
  static const double headline = 28;
  static const double display = 36;
}
