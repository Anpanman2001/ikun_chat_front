import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_theme_scope.dart';

/// 头像尺寸：与设计稿 SM/MD/LG 对齐。
enum AppAvatarSize { small, medium, large }

/// 统一头像：支持图片或文字首字母，颜色与字号来自主题 Token。
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initial,
    this.imageUrl,
    this.size = AppAvatarSize.medium,
    this.diameter,
    this.onTap,
  });

  final String initial;
  final String? imageUrl;
  final AppAvatarSize size;

  /// 自定义直径：不传时沿用 [AppAvatarSize] 的默认尺寸。
  final double? diameter;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveDiameter =
        diameter ??
        switch (size) {
          AppAvatarSize.small => 32.0,
          AppAvatarSize.medium => 40.0,
          AppAvatarSize.large => 48.0,
        };
    final fontSet = switch (size) {
      AppAvatarSize.small => AppFontSet.labelSmall,
      AppAvatarSize.medium => AppFontSet.body,
      AppAvatarSize.large => AppFontSet.titleSmall,
    };

    final avatar = Container(
      width: effectiveDiameter,
      height: effectiveDiameter,
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.fillPrimarySubtle),
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _initial(context, fontSet),
            )
          : _initial(context, fontSet),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }

  Widget _initial(BuildContext context, AppFontSet fontSet) {
    return Center(
      child: Text(
        initial,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context
            .appTypography(fontSet)
            .textStyle
            .copyWith(color: context.appColor(AppColorSet.fillPrimary)),
      ),
    );
  }
}
