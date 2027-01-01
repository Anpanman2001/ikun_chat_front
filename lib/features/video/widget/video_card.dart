import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../model/video_item.dart';

/// 解析接口返回的相对图片地址；外部完整 URL 原样返回。
String resolveVideoImageUrl(String? url) {
  if (url == null || url.trim().isEmpty) return '';
  final trimmed = url.trim();
  return trimmed.startsWith('http') ? trimmed : '${AppConfig.baseUrl}$trimmed';
}

/// 双列瀑布流中的图上叠字视频海报卡（P7 视觉优先版）。
class VideoCard extends StatelessWidget {
  const VideoCard({super.key, required this.video, required this.onTap});

  final VideoItem video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.appShape(AppShapeSet.radiusLg);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final cover = resolveVideoImageUrl(video.coverUrl);
    final authorInitial = video.author.isNotEmpty ? video.author[0] : '?';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: context.appColor(AppColorSet.shadow),
            blurRadius: AppSpacing.md,
            offset: const Offset(0, AppSpacing.xs),
          ),
        ],
      ),
      child: Material(
        color: context.appColor(AppColorSet.surface),
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: AppNetworkImage(imageUrl: cover, fit: BoxFit.cover),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 110,
                  child: AppImageScrim(
                    topAlpha: 0,
                    bottomAlpha: 0.82,
                    radius: 0,
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: VideoDurationPill(label: video.durationLabel),
                ),
                Positioned(
                  left: AppSpacing.sm + 2,
                  right: AppSpacing.sm + 2,
                  bottom: AppSpacing.md,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        video.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.label)
                            .textStyle
                            .copyWith(
                              color: onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          AppAvatar(
                            initial: authorInitial,
                            imageUrl: resolveVideoImageUrl(video.authorAvatar),
                            diameter: 18,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              video.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context
                                  .appTypography(AppFontSet.caption)
                                  .textStyle
                                  .copyWith(
                                    color: onPrimary.withValues(alpha: 0.92),
                                    fontSize: 11,
                                  ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(AppIcons.heart, size: 11, color: onPrimary),
                          const SizedBox(width: 2),
                          Text(
                            video.likeCount > 0
                                ? video.likeLabel
                                : video.playLabel,
                            style: context
                                .appTypography(AppFontSet.caption)
                                .textStyle
                                .copyWith(color: onPrimary, fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 半透明黑底胶囊（时长 / 标签等图片角标）。
class VideoDurationPill extends StatelessWidget {
  const VideoDurationPill({
    super.key,
    required this.label,
    this.background,
    this.child,
  });

  final String label;
  final Color? background;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
            background ??
            context.appColor(AppColorSet.textPrimary).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusPill),
        ),
      ),
      child:
          child ??
          Text(
            label,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(
                  color: context.appColor(AppColorSet.textOnPrimary),
                  fontSize: 10,
                  height: 14 / 10,
                  fontWeight: FontWeight.w600,
                ),
          ),
    );
  }
}
