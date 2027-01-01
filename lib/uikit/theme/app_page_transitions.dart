import 'package:flutter/material.dart';

/// 全局页面转场：新页从右侧滑入（从右往左），被覆盖页小幅左移退让。
///
/// 通过 `MaterialApp` 的 `pageTransitionsTheme` 注册到全部平台，
/// 使所有 `MaterialPageRoute`（含二级页）统一使用该转场。
class AppSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const AppSlidePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(
      parent: animation,
      curve: _Transitions.curve,
      reverseCurve: _Transitions.reverseCurve,
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: _Transitions.curve,
      reverseCurve: _Transitions.reverseCurve,
    );
    return SlideTransition(
      position: Tween<Offset>(
        begin: _Transitions.enterOffset,
        end: Offset.zero,
      ).animate(enter),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset.zero,
          end: _Transitions.exitOffset,
        ).animate(exit),
        child: child,
      ),
    );
  }
}

abstract class _Transitions {
  static const Curve curve = Curves.easeOutCubic;
  static const Curve reverseCurve = Curves.easeInCubic;
  static const Offset enterOffset = Offset(1, 0);
  static const Offset exitOffset = Offset(-0.25, 0);
}
