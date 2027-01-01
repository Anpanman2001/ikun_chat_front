import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';

/// 底部 Tab 的展示数据。
class AppTabItem {
  const AppTabItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// 与设计稿一致的底部导航：图标 + 文案 + 选中指示条。
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.index,
    required this.items,
    required this.onTap,
    this.dark = false,
  });

  final int index;
  final List<AppTabItem> items;
  final ValueChanged<int> onTap;

  /// 深色模式：用于暗夜游戏中心等深色一级页底部导航。
  final bool dark;

  static const double _inactiveDarkAlpha = 0.56;

  @override
  Widget build(BuildContext context) {
    final active = dark
        ? context.appColor(AppColorSet.brandAccent)
        : context.appColor(AppColorSet.fillPrimary);
    final inactive = dark
        ? context
              .appColor(AppColorSet.textOnPrimary)
              .withValues(alpha: _inactiveDarkAlpha)
        : context.appColor(AppColorSet.textTertiary);
    final bg = dark
        ? context.appColor(AppColorSet.gameCardSurface)
        : context.appColor(AppColorSet.surface);
    final borderColor = dark
        ? active.withValues(alpha: 0.22)
        : context.appColor(AppColorSet.border);

    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: borderColor,
            width: context.appShape(AppShapeSet.borderWidthThin),
          ),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++)
            Expanded(child: _item(context, i, items[i], active, inactive)),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    int i,
    AppTabItem item,
    Color active,
    Color inactive,
  ) {
    final selected = i == index;
    final color = selected ? active : inactive;

    return GestureDetector(
      onTap: () => onTap(i),
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          if (selected)
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 20,
                height: 3,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusXs),
                  ),
                ),
              ),
            ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, size: 22, color: color),
                SizedBox(height: AppSpacing.xs / 2),
                Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: color,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
