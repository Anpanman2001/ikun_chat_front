import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme_scope.dart';

/// 卡片视觉样式。
enum AppCardStyle { surface, glass, brandWash }

/// 统一卡片容器：圆角、描边、阴影全部来自主题 Token。
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.style = AppCardStyle.surface,
    this.onTap,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final AppCardStyle style;
  final VoidCallback? onTap;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = context.appShape(AppShapeSet.radiusCard);
    final borderWidth = context.appShape(AppShapeSet.borderWidthThin);
    final background = switch (style) {
      AppCardStyle.surface => context.appColor(AppColorSet.surface),
      AppCardStyle.glass => context.appColor(AppColorSet.glassSurface),
      AppCardStyle.brandWash => context.appColor(AppColorSet.brandWash),
    };
    final borderColor = style == AppCardStyle.glass
        ? context.appColor(AppColorSet.glassBorder)
        : context.appColor(AppColorSet.border);

    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: context.appColor(AppColorSet.shadow),
                  blurRadius: AppSpacing.xl,
                  offset: Offset(0, AppSpacing.sm),
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (onTap == null) return card;

    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: card,
      ),
    );
  }
}
