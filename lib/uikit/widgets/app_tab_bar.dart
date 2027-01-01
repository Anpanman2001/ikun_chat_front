import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_theme_scope.dart';

/// 底部 Tab 的展示数据。
class AppTabItem {
  const AppTabItem({
    required this.icon,
    required this.label,
    this.showDot = false,
  });

  final IconData icon;
  final String label;
  final bool showDot;
}

/// 与设计稿一致的底部导航：52 高、图标 + 10 号文案 + 顶部 28×3 选中指示条。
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

  @override
  Widget build(BuildContext context) {
    final active = dark
        ? context.appColor(AppColorSet.brandAccent)
        : context.appColor(AppColorSet.fillPrimary);
    final inactive = dark
        ? context.appColor(AppColorSet.gameTabInactive)
        : context.appColor(AppColorSet.textTertiary);
    final bg = dark
        ? context.appColor(AppColorSet.gameTabSurface)
        : context.appColor(AppColorSet.surface);
    final borderColor = dark
        ? context.appColor(AppColorSet.gameTabBorder)
        : context.appColor(AppColorSet.border);

    return Container(
      height: 52,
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
    final indicatorColor = selected
        ? color
        : context.appColor(AppColorSet.transparent);

    return GestureDetector(
      onTap: () => onTap(i),
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          const SizedBox(height: 2),
          Container(
            width: 28,
            height: 3,
            decoration: BoxDecoration(
              color: indicatorColor,
              borderRadius: BorderRadius.circular(
                context.appShape(AppShapeSet.radiusXs),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(item.icon, size: 20, color: color),
              if (item.showDot)
                Positioned(
                  right: -4,
                  top: -3,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.appColor(AppColorSet.fillDanger),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(
                  color: color,
                  fontSize: 10,
                  height: 14 / 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
