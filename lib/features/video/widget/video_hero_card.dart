import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_avatar.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../model/video_item.dart';
import 'video_card.dart';

/// 视频页全幅精选封面（P7 Hero）：铺满宽度 + 播放圆钮 + 渐变叠字信息。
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Material(
        color: context.appColor(AppColorSet.surface),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusXl),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 216,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(imageUrl: cover, fit: BoxFit.cover),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 132,
                  child: const AppImageScrim(
                    topAlpha: 0,
                    bottomAlpha: 0.82,
                    radius: 0,
                  ),
                ),
                Positioned(
                  top: AppSpacing.md,
                  left: AppSpacing.md,
                  child: VideoDurationPill(
                    label: l10n.videoFeaturedTag,
                    background: context
                        .appColor(AppColorSet.textPrimary)
                        .withValues(alpha: 0.45),
                  ),
                ),
                Center(
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: onPrimary.withValues(alpha: 0.92),
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      size: 28,
                      color: context.appColor(AppColorSet.fillPrimary),
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.lg,
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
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
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(1.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: onPrimary,
                                  ),
                                  child: AppAvatar(
                                    initial: video.author.isNotEmpty
                                        ? video.author[0]
                                        : '?',
                                    imageUrl: avatarUrl,
                                    diameter: 24,
                                  ),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                Icon(
                                  Icons.play_arrow_rounded,
                                  size: 14,
                                  color: onPrimary,
                                ),
                                SizedBox(width: 2),
                                Text(
                                  l10n.videoPlayCount(video.playLabel),
                                  style: context
                                      .appTypography(AppFontSet.caption)
                                      .textStyle
                                      .copyWith(color: onPrimary),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      VideoDurationPill(label: video.durationLabel),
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
