import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';

/// 状态点语义：成功 / 警告 / 危险 / 信息。
enum AppStatusTone { success, warning, danger, info }

/// 语义状态点：可单独展示，也可附带一行辅助文案。
class AppStatusDot extends StatelessWidget {
  const AppStatusDot({
    super.key,
    required this.tone,
    this.size = AppSpacing.md,
    this.label,
  });

  final AppStatusTone tone;
  final double size;
  final String? label;

  AppColorSet get _color => switch (tone) {
    AppStatusTone.success => AppColorSet.success,
    AppStatusTone.warning => AppColorSet.warning,
    AppStatusTone.danger => AppColorSet.danger,
    AppStatusTone.info => AppColorSet.info,
  };

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.appColor(_color),
        shape: BoxShape.circle,
      ),
    );
    if (label == null) return dot;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dot,
        SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.appTypography(AppFontSet.caption).textStyle.copyWith(
              color: context.appColor(AppColorSet.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
