import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../../../utils/app_assets.dart';
import '../model/video_item.dart';

/// 解析接口返回的相对图片地址；外部完整 URL 原样返回。
String resolveVideoImageUrl(String? url) {
  if (url == null || url.trim().isEmpty) return '';
  final trimmed = url.trim();
  return trimmed.startsWith('http') ? trimmed : '${AppConfig.baseUrl}$trimmed';
}

/// 双列瀑布流海报卡：对齐 P7-3（158×210、左上分类胶囊、右上 20 高时长胶囊、底部 12 号标题与作者行）。
class VideoCard extends StatelessWidget {
  const VideoCard({
    super.key,
    required this.video,
    required this.onTap,
    this.tagLabel,
  });

  final VideoItem video;
  final VoidCallback onTap;
  final String? tagLabel;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final cover = resolveVideoImageUrl(video.coverUrl);
    final authorInitial = video.author.isNotEmpty ? video.author[0] : '?';
    final faceFallback = AppAssets
        .storyFaceAssets[video.id.abs() % AppAssets.storyFaceAssets.length];
    final tag = tagLabel?.trim() ?? '';

    return Material(
      color: context.appColor(AppColorSet.surface),
      borderRadius: BorderRadius.circular(AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 158 / 210,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(
                imageUrl: cover,
                fit: BoxFit.cover,
                fallbackAsset: AppAssets.gameNebula,
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 100,
                child: AppImageScrim(topAlpha: 0, bottomAlpha: 0.8, radius: 0),
              ),
              if (tag.isNotEmpty)
                Positioned(
                  top: 8,
                  left: 8,
                  child: VideoDurationPill(label: tag),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: VideoDurationPill(label: video.durationLabel),
              ),
              Positioned(
                left: 10,
                right: 8,
                bottom: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      video.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.labelSmall)
                          .textStyle
                          .copyWith(
                            color: onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            height: 20 / 12,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        AppAvatar(
                          initial: authorInitial,
                          imageUrl: resolveVideoImageUrl(video.authorAvatar),
                          fallbackAsset: faceFallback,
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
                                  color: onPrimary.withValues(alpha: 0.94),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w400,
                                  height: 16 / 9.5,
                                ),
                          ),
                        ),
                        Icon(
                          Icons.favorite_border_rounded,
                          size: 11,
                          color: onPrimary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          video.likeCount > 0
                              ? video.likeLabel
                              : video.playLabel,
                          maxLines: 1,
                          style: context
                              .appTypography(AppFontSet.caption)
                              .textStyle
                              .copyWith(
                                color: onPrimary,
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                height: 16 / 9,
                              ),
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
    this.height = 20,
    this.fontSize = 9,
  });

  final String label;
  final Color? background;
  final Widget? child;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
            background ??
            context.appColor(AppColorSet.textPrimary).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(height / 2),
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
                  fontSize: fontSize,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                ),
          ),
    );
  }
}
