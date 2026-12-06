import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_card.dart';
import '../model/video_item.dart';

/// 双列信息流中的视频卡片。
class VideoCard extends StatelessWidget {
  const VideoCard({super.key, required this.video, required this.onTap});

  final VideoItem video;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.xs),
      showShadow: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(
              context.appShape(AppShapeSet.radiusMd),
            ),
            child: AspectRatio(aspectRatio: 16 / 9, child: _cover(context)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.titleSmall)
                      .textStyle
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Icon(
                      Icons.play_arrow_outlined,
                      size: AppSpacing.lg,
                      color: context.appColor(AppColorSet.textTertiary),
                    ),
                    SizedBox(width: AppSpacing.xs / 2),
                    Text(
                      l10n.videoPlayCount(video.playLabel),
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textSecondary),
                          ),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.videoDanmakuCount(video.danmakuLabel),
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textTertiary),
                          ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xs / 2),
                Text(
                  video.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textTertiary),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cover(BuildContext context) {
    final cover = video.coverUrl;
    final overlay = Positioned(
      left: AppSpacing.xs,
      right: AppSpacing.xs,
      bottom: AppSpacing.xs,
      child: Row(
        children: [
          Icon(
            Icons.play_arrow,
            size: AppSpacing.lg,
            color: context.appColor(AppColorSet.textOnPrimary),
          ),
          Text(
            video.playLabel,
            style: context
                .appTypography(AppFontSet.caption)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.textOnPrimary)),
          ),
          const Spacer(),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.xs / 2,
            ),
            decoration: BoxDecoration(
              color: context.appColor(AppColorSet.overlayScrim),
              borderRadius: BorderRadius.circular(
                context.appShape(AppShapeSet.radiusSm),
              ),
            ),
            child: Text(
              video.durationLabel,
              style: context
                  .appTypography(AppFontSet.caption)
                  .textStyle
                  .copyWith(color: context.appColor(AppColorSet.textOnPrimary)),
            ),
          ),
        ],
      ),
    );

    return Stack(
      children: [
        if (cover != null && cover.isNotEmpty)
          Image.network(
            cover.startsWith('http') ? cover : '${AppConfig.baseUrl}$cover',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _placeholder(context),
          )
        else
          _placeholder(context),
        overlay,
      ],
    );
  }

  Widget _placeholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.appColor(AppColorSet.fillPrimary),
            context.appColor(AppColorSet.fillPrimaryStrong),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.play_circle_outline,
          size: AppSpacing.xxl * 2,
          color: context.appColor(AppColorSet.textOnPrimary),
        ),
      ),
    );
  }
}
