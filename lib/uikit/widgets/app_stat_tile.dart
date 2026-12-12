import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';
import 'app_card.dart';

/// 数据指标卡：用于首页、游戏、个人中心的 Bento 网格。
class AppStatTile extends StatelessWidget {
  const AppStatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.accent = AppColorSet.fillPrimary,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final AppColorSet accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accentColor = context.appColor(accent);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Container(
              width: AppSpacing.xl + AppSpacing.sm,
              height: AppSpacing.xl + AppSpacing.sm,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(
                  context.appShape(AppShapeSet.radiusMd),
                ),
              ),
              child: Icon(icon, size: AppSpacing.xl, color: accentColor),
            ),
          SizedBox(height: AppSpacing.md),
          Text(
            value,
            style: context
                .appTypography(AppFontSet.titleLarge)
                .textStyle
                .copyWith(
                  color: context.appColor(AppColorSet.textPrimary),
                  fontWeight: FontWeight.w700,
                ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textSecondary)),
          ),
        ],
      ),
    );
  }
}
