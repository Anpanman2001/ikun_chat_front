import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_font_set.dart';
import '../theme/app_theme_scope.dart';
import 'app_network_image.dart';

/// 头像尺寸：与设计稿 SM/MD/LG 对齐。
enum AppAvatarSize { small, medium, large }

/// 统一头像：支持图片或文字首字母，颜色与字号来自主题 Token。
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.initial,
    this.imageUrl,
    this.fallbackAsset,
    this.size = AppAvatarSize.medium,
    this.diameter,
    this.onTap,
  });

  final String initial;
  final String? imageUrl;

  /// 网络头像为空或加载失败时的本地兜底头像资源；未传则回退首字母。
  final String? fallbackAsset;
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
      child: _buildContent(context, fontSet),
    );

    if (onTap == null) return avatar;
    return GestureDetector(onTap: onTap, child: avatar);
  }

  Widget _buildContent(BuildContext context, AppFontSet fontSet) {
    final url = imageUrl?.trim() ?? '';
    final asset = fallbackAsset;
    if (asset != null && asset.isNotEmpty) {
      if (url.isEmpty) {
        return Image.asset(
          asset,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _initial(context, fontSet),
        );
      }
      return AppNetworkImage(
        imageUrl: url,
        fit: BoxFit.cover,
        fallbackAsset: asset,
      );
    }
    if (url.isNotEmpty) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _initial(context, fontSet),
      );
    }
    return _initial(context, fontSet);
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
