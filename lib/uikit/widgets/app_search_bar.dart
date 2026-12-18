import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_icons.dart';
import '../theme/app_font_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_theme_scope.dart';

/// 搜索框：标准态用于 Feed，紧凑态用于聊天/会话筛选。
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.onTrailingTap,
    this.compact = false,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTrailingTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final radius = context.appShape(
      compact ? AppShapeSet.radiusSm : AppShapeSet.radiusMd,
    );
    final fill = context.appColor(
      compact ? AppColorSet.fillPrimarySubtle : AppColorSet.surface,
    );
    final borderColor = context.appColor(AppColorSet.border);

    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: context.appTypography(AppFontSet.body).textStyle,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: context.appTypography(AppFontSet.body).textStyle.copyWith(
              color: context.appColor(AppColorSet.textTertiary),
            ),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14,
          vertical: compact ? 8 : 12,
        ),
        prefixIcon: Icon(
          AppIcons.search,
          size: compact ? 18 : 20,
          color: context.appColor(AppColorSet.textSecondary),
        ),
        suffixIcon: onTrailingTap == null
            ? null
            : IconButton(
                icon: Icon(
                  AppIcons.plus,
                  size: compact ? 18 : 20,
                  color: context.appColor(AppColorSet.textSecondary),
                ),
                onPressed: onTrailingTap,
                splashRadius: 20,
              ),
        filled: true,
        fillColor: fill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: compact
              ? BorderSide.none
              : BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: compact
              ? BorderSide.none
              : BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(
            color: context.appColor(AppColorSet.focus),
          ),
        ),
      ),
    );
  }
}
