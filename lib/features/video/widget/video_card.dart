import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_badge.dart';
import '../../../uikit/widgets/app_card.dart';
import '../../../uikit/widgets/app_status_dot.dart';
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(
              context.appShape(AppShapeSet.radiusSm),
            ),
            child: AspectRatio(
              aspectRatio: 156 / 72,
              child: _cover(context, l10n),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appTypography(AppFontSet.titleSmall).textStyle,
                ),
                SizedBox(height: AppSpacing.xs / 2),
                Row(
                  children: [
                    Icon(
                      AppIcons.video,
                      size: AppSpacing.lg,
                      color: context.appColor(AppColorSet.textTertiary),
                    ),
                    SizedBox(width: AppSpacing.xs / 2),
                    Flexible(
                      child: Text(
                        l10n.videoPlayCount(video.playLabel),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.textSecondary,
                              ),
                            ),
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        l10n.videoDanmakuCount(video.danmakuLabel),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.textTertiary),
                            ),
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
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
                    ),
                    Flexible(
                      child: AppStatusDot(
                        tone: video.playCount >= 10000
                            ? AppStatusTone.success
                            : AppStatusTone.info,
                        size: AppSpacing.sm,
                        label: video.playCount >= 10000
                            ? l10n.videoCategoryHot
                            : l10n.videoPlayableStatus,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cover(BuildContext context, AppLocalizations l10n) {
    final cover = video.coverUrl;
    final topOverlay = Positioned(
      left: AppSpacing.xs,
      top: AppSpacing.xs,
      child: AppBadge(
        label: l10n.videoCategoryLabel(video.category),
        tone: AppColorSet.fillPrimary,
      ),
    );
    final bottomOverlay = Positioned(
      left: AppSpacing.xs,
      right: AppSpacing.xs,
      bottom: AppSpacing.xs,
      child: Row(
        children: [
          Icon(
            AppIcons.video,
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
        Positioned.fill(
          child: cover != null && cover.isNotEmpty
              ? Image.network(
                  cover.startsWith('http')
                      ? cover
                      : '${AppConfig.baseUrl}$cover',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _placeholder(context),
                )
              : _placeholder(context),
        ),
        topOverlay,
        bottomOverlay,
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
          AppIcons.video,
          size: AppSpacing.xxl * 2,
          color: context.appColor(AppColorSet.textOnPrimary),
        ),
      ),
    );
  }
}
