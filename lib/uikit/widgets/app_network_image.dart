import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_color_set.dart';
import '../theme/app_shape_set.dart';
import '../theme/app_theme_scope.dart';

/// 统一网络图片：带磁盘缓存、品牌渐变占位与失败兜底。
///
/// 仅接收完整可访问 URL（相对地址由调用方在业务层解析），保持 uikit 不依赖 core 网络配置。
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius,
    this.fallbackAsset,
  });

  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double? radius;

  /// 图片为空或加载失败时优先展示的本地兜底资源。
  final String? fallbackAsset;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim() ?? '';
    Widget image;
    if (url.isEmpty) {
      image = _fallback(context);
    } else {
      image = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, _) => _placeholder(context),
        errorWidget: (context, _, _) => _fallback(context),
      );
    }
    if (radius != null && radius! > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius!),
        child: image,
      );
    }
    return image;
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appColor(AppColorSet.fillPrimary),
            context.appColor(AppColorSet.fillPrimaryStrong),
          ],
        ),
      ),
      child: fallbackAsset != null
          ? Image.asset(fallbackAsset!, width: width, height: height, fit: fit)
          : null,
    );
  }

  Widget _fallback(BuildContext context) {
    final asset = fallbackAsset;
    if (asset != null) {
      return Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _gradientFallback(context),
      );
    }
    return _gradientFallback(context);
  }

  Widget _gradientFallback(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appColor(AppColorSet.fillPrimary),
            context.appColor(AppColorSet.fillPrimaryStrong),
          ],
        ),
      ),
    );
  }
}

/// 图片上的底部渐变蒙版，保证叠放的白色文字在亮色图片上也可读。
class AppImageScrim extends StatelessWidget {
  const AppImageScrim({
    super.key,
    this.topAlpha = 0,
    this.bottomAlpha = 0.78,
    this.radius,
  });

  final double topAlpha;
  final double bottomAlpha;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? context.appShape(AppShapeSet.radiusCard);
    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              context
                  .appColor(AppColorSet.textPrimary)
                  .withValues(alpha: topAlpha),
              context
                  .appColor(AppColorSet.textPrimary)
                  .withValues(alpha: bottomAlpha),
            ],
          ),
        ),
      ),
    );
  }
}
