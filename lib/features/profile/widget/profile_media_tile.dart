import 'package:flutter/material.dart';

import 'package:chatfront/uikit/theme/app_color_set.dart';
import 'package:chatfront/uikit/theme/app_font_set.dart';
import 'package:chatfront/uikit/theme/app_icons.dart';
import 'package:chatfront/uikit/theme/app_shape_set.dart';
import 'package:chatfront/uikit/theme/app_spacing.dart';
import 'package:chatfront/uikit/theme/app_theme_scope.dart';
import 'package:chatfront/uikit/widgets/app_card.dart';

import '../model/profile_media_item.dart';

class ProfileMediaTile extends StatelessWidget {
  const ProfileMediaTile({
    super.key,
    required this.item,
    this.trailing,
    this.onTap,
  });

  final ProfileMediaItem item;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = _toneColors(context, item.tone);
    final titleStyle = context.appTypography(AppFontSet.titleSmall).textStyle.copyWith(
          color: context.appColor(AppColorSet.textPrimary),
        );
    final secondaryStyle = context.appTypography(AppFontSet.caption).textStyle.copyWith(
          color: context.appColor(AppColorSet.textSecondary),
        );

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Thumbnail(background: background, foreground: foreground),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: titleStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.xs),
                Text(item.subtitle, style: secondaryStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.sm),
                if (item.progress > 0)
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            context.appShape(AppShapeSet.radiusPill),
                          ),
                          child: LinearProgressIndicator(
                            value: item.progress / 100,
                            minHeight: 4,
                            backgroundColor: context.appColor(AppColorSet.fillNeutral),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              context.appColor(AppColorSet.fillPrimary),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        item.meta,
                        style: secondaryStyle.copyWith(
                          color: context.appColor(AppColorSet.fillPrimary),
                        ),
                      ),
                    ],
                  )
                else
                  Text(item.meta, style: secondaryStyle, maxLines: 1),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );
  }

  (Color, Color) _toneColors(BuildContext context, ProfileMediaTone tone) {
    switch (tone) {
      case ProfileMediaTone.info:
        return (
          context.appColor(AppColorSet.fillInfoSubtle),
          context.appColor(AppColorSet.fillInfo),
        );
      case ProfileMediaTone.success:
        return (
          context.appColor(AppColorSet.fillSuccessSubtle),
          context.appColor(AppColorSet.fillSuccess),
        );
      case ProfileMediaTone.warning:
        return (
          context.appColor(AppColorSet.fillWarningSubtle),
          context.appColor(AppColorSet.fillWarning),
        );
      case ProfileMediaTone.primary:
        return (
          context.appColor(AppColorSet.fillPrimarySubtle),
          context.appColor(AppColorSet.fillPrimary),
        );
    }
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.background, required this.foreground});

  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusMd),
        ),
      ),
      child: Center(
        child: Icon(
          AppIcons.video,
          size: AppSpacing.xl,
          color: foreground,
        ),
      ),
    );
  }
}
