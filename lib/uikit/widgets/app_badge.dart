import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';

/// 小徽标：用于等级、状态、未读数等轻量信息。
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.label,
    this.tone = AppColorSet.fillPrimary,
    this.icon,
  });

  final String label;
  final AppColorSet tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = context.appColor(tone);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusPill),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSpacing.lg, color: color),
            SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: context
                .appTypography(AppFontSet.labelSmall)
                .textStyle
                .copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
