import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/app_spacing.dart';

/// 通用页头组件：左侧动作（返回 / 关闭 / 其他语义箭头）、中间名称、右侧图标。
///
/// 左侧与右侧动作必须设置 `onPress` 才可点击——ForUI 对回调为空的
/// `FHeaderAction` 会禁用该动作，使其不响应触摸。
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.leading = const [],
    this.trailing = const [],
    this.titleAlignment = Alignment.center,
    this.style = const FHeaderStyleDelta.delta(
      constraints: BoxConstraints(),
      padding: EdgeInsetsGeometryDelta.value(
        EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      titleTextStyle: TextStyleDelta.delta(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
  });

  /// 中间的页面名称。
  final Widget title;

  /// 左侧动作列表：传已配置 `onPress` 的 `FHeaderAction.back()`、
  /// `FHeaderAction.x()` 或自定义 `icon:` 的 `FHeaderAction`。
  final List<Widget> leading;

  /// 右侧动作列表：传任意有含义且已配置 `onPress` 的图标动作。
  final List<Widget> trailing;

  /// 标题的对齐方式，默认居中。
  final AlignmentGeometry titleAlignment;

  /// 透传给 ForUI 的样式增量；默认使用与设计稿对齐的紧凑页头样式。
  final FHeaderStyleDelta style;

  @override
  Widget build(BuildContext context) {
    return FHeader.nested(
      title: title,
      prefixes: leading,
      suffixes: trailing,
      titleAlignment: titleAlignment,
      style: style,
    );
  }
}
