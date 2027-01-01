import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../../../utils/app_assets.dart';
import '../model/video_item.dart';
import 'video_card.dart';

/// 视频页通栏精选封面（P7-3 Hero）：360×232 满宽直角、紫点玻璃标签、上移白圆播放键与底部双行信息。
class VideoHeroCard extends StatelessWidget {
  const VideoHeroCard({super.key, required this.video, required this.onTap});

  final VideoItem video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final cover = resolveVideoImageUrl(video.coverUrl);
    final avatarUrl = resolveVideoImageUrl(video.authorAvatar);
    final likeText = video.likeCount > 0 ? video.likeLabel : video.playLabel;

    return Material(
      color: context.appColor(AppColorSet.surface),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 232,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppNetworkImage(
                imageUrl: cover,
                fit: BoxFit.cover,
                fallbackAsset: AppAssets.videoHero,
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 180,
                child: AppImageScrim(topAlpha: 0, bottomAlpha: 0.78, radius: 0),
              ),
              Positioned(
                top: 12,
                left: AppSpacing.lg,
                child: Container(
                  height: 24,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: context
                        .appColor(AppColorSet.textPrimary)
                        .withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.appColor(AppColorSet.brandAccent),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        l10n.videoFeaturedTag,
                        maxLines: 1,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: onPrimary,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 42,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: onPrimary.withValues(alpha: 0.92),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: 24,
                        color: context.appColor(AppColorSet.fillPrimary),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.lg,
                right: 14,
                bottom: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: onPrimary,
                      ),
                      child: AppAvatar(
                        initial: video.author.isNotEmpty
                            ? video.author[0]
                            : '?',
                        imageUrl: avatarUrl,
                        fallbackAsset: AppAssets.face3,
                        diameter: 30,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            video.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context
                                .appTypography(AppFontSet.titleSmall)
                                .textStyle
                                .copyWith(
                                  color: onPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  height: 24 / 16,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              Icon(
                                Icons.favorite_rounded,
                                size: 12,
                                color: context.appColor(AppColorSet.likeRose),
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                likeText,
                                maxLines: 1,
                                style: context
                                    .appTypography(AppFontSet.caption)
                                    .textStyle
                                    .copyWith(
                                      color: onPrimary,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  l10n.videoPlaysSuffix(video.playLabel),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context
                                      .appTypography(AppFontSet.caption)
                                      .textStyle
                                      .copyWith(
                                        color: onPrimary.withValues(alpha: 0.9),
                                        fontSize: 10,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    VideoDurationPill(
                      label: video.durationLabel,
                      height: 22,
                      fontSize: 9.5,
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
