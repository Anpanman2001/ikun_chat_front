import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';

/// 按钮视觉变体。
enum AppButtonVariant { primary, secondary, ghost, destructive }

/// 统一按钮：颜色、圆角、禁用态均来自主题 Token。
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final radius = context.appShape(AppShapeSet.radiusPill);
    final height = AppSpacing.xl * 2;

    final (background, foreground, borderColor) = switch (variant) {
      AppButtonVariant.primary => (
        context.appColor(AppColorSet.fillPrimary),
        context.appColor(AppColorSet.textOnPrimary),
        context.appColor(AppColorSet.transparent),
      ),
      AppButtonVariant.secondary => (
        context.appColor(AppColorSet.fillPrimarySubtle),
        context.appColor(AppColorSet.fillPrimary),
        context.appColor(AppColorSet.border),
      ),
      AppButtonVariant.ghost => (
        context.appColor(AppColorSet.transparent),
        context.appColor(AppColorSet.textPrimary),
        context.appColor(AppColorSet.border),
      ),
      AppButtonVariant.destructive => (
        context.appColor(AppColorSet.fillDangerSubtle),
        context.appColor(AppColorSet.fillDanger),
        context.appColor(AppColorSet.border),
      ),
    };

    final effectiveBackground = enabled
        ? background
        : context.appColor(AppColorSet.surfaceDisabled);
    final effectiveForeground = enabled
        ? foreground
        : context.appColor(AppColorSet.textTertiary);

    final content = SizedBox(
      height: height,
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            SizedBox(
              width: AppSpacing.lg,
              height: AppSpacing.lg,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(effectiveForeground),
              ),
            )
          else if (icon != null) ...[
            Icon(icon, size: AppSpacing.xl, color: effectiveForeground),
            SizedBox(width: AppSpacing.sm),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: context
                  .appTypography(AppFontSet.label)
                  .textStyle
                  .copyWith(
                    color: effectiveForeground,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );

    final button = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: effectiveBackground,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: enabled
              ? borderColor
              : context.appColor(AppColorSet.transparent),
          width: context.appShape(AppShapeSet.borderWidth),
        ),
      ),
      child: content,
    );

    return SizedBox(
      width: expanded ? double.infinity : null,
      child: Material(
        color: context.appColor(AppColorSet.transparent),
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: enabled ? onPressed : null,
          borderRadius: BorderRadius.circular(radius),
          child: button,
        ),
      ),
    );
  }
}
