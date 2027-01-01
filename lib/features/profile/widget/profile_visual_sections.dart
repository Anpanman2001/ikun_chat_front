import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 我的页三栏数据卡（沿用现有关注/粉丝/获赞数据绑定）。
class ProfileStatsBanner extends StatelessWidget {
  const ProfileStatsBanner({
    super.key,
    required this.followers,
    required this.fans,
    required this.likes,
  });

  final String followers;
  final String fans;
  final String likes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (l10n.profileFollowers, followers),
      (l10n.profileFans, fans),
      (l10n.profileLikes, likes),
    ];
    return Container(
      height: 64,
      decoration: _surfaceDecoration(context),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 32,
                color: context.appColor(AppColorSet.divider),
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    items[i].$2,
                    style: context
                        .appTypography(AppFontSet.title)
                        .textStyle
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    items[i].$1,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.textSecondary),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 签到福利渐变视觉大卡：跳转已上线的每日签到页。
class ProfileCheckInCard extends StatelessWidget {
  const ProfileCheckInCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = context.appColor(AppColorSet.fillPrimary);
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          height: 98,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primary,
                context.appColor(AppColorSet.fillPrimaryStrong),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: 0.24),
                blurRadius: AppSpacing.xl,
                offset: const Offset(0, AppSpacing.sm),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                right: 92,
                bottom: -20,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context
                        .appColor(AppColorSet.textOnPrimary)
                        .withValues(alpha: 0.12),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  100,
                  AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: context
                            .appColor(AppColorSet.textOnPrimary)
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(
                          context.appShape(AppShapeSet.radiusPill),
                        ),
                      ),
                      child: Text(
                        l10n.welfarePageTitle,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.textOnPrimary,
                              ),
                              fontSize: 11,
                              height: 16 / 11,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      l10n.profileCheckInTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.titleSmall)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textOnPrimary),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      l10n.profileCheckInSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context
                                .appColor(AppColorSet.textOnPrimary)
                                .withValues(alpha: 0.88),
                          ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: AppSpacing.lg,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    height: 34,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    decoration: BoxDecoration(
                      color: context.appColor(AppColorSet.textOnPrimary),
                      borderRadius: BorderRadius.circular(
                        context.appShape(AppShapeSet.radiusPill),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.profileCheckInAction,
                          style: context
                              .appTypography(AppFontSet.labelSmall)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.fillPrimaryStrong,
                                ),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        Icon(
                          AppIcons.chevronRight,
                          size: 14,
                          color: context.appColor(
                            AppColorSet.fillPrimaryStrong,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: AppSpacing.lg + 26,
                top: AppSpacing.sm,
                child: _CoinBadge(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoinBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appColor(AppColorSet.warningSoft),
            context.appColor(AppColorSet.warning),
          ],
        ),
        border: Border.all(
          color: context.appColor(AppColorSet.textOnPrimary),
          width: 1.5,
        ),
      ),
      child: Icon(
        AppIcons.gift,
        size: 16,
        color: context.appColor(AppColorSet.fillPrimaryStrong),
      ),
    );
  }
}

/// 四色渐变图标宫格：映射作品 / 收藏 / 历史 / 消息四个真实二级页。
class ProfileColorGridCard extends StatelessWidget {
  const ProfileColorGridCard({
    super.key,
    required this.onWorks,
    required this.onFavorites,
    required this.onHistory,
    required this.onMessages,
  });

  final VoidCallback onWorks;
  final VoidCallback onFavorites;
  final VoidCallback onHistory;
  final VoidCallback onMessages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (
        l10n.profileWorks,
        AppIcons.video,
        [
          context.appColor(AppColorSet.fillPrimary),
          context.appColor(AppColorSet.fillPrimaryStrong),
        ],
        onWorks,
      ),
      (
        l10n.profileFavorites,
        AppIcons.favorite,
        [
          context.appColor(AppColorSet.warningSoft),
          context.appColor(AppColorSet.warning),
        ],
        onFavorites,
      ),
      (
        l10n.profileHistory,
        AppIcons.history,
        [
          context.appColor(AppColorSet.accentPink),
          context.appColor(AppColorSet.danger),
        ],
        onHistory,
      ),
      (
        l10n.profileMessages,
        AppIcons.message,
        [
          context.appColor(AppColorSet.accentTeal),
          context.appColor(AppColorSet.info),
        ],
        onMessages,
      ),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      decoration: _surfaceDecoration(context),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                onTap: item.$4,
                borderRadius: BorderRadius.circular(
                  context.appShape(AppShapeSet.radiusSm),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: item.$3,
                        ),
                        borderRadius: BorderRadius.circular(
                          context.appShape(AppShapeSet.radiusMd),
                        ),
                      ),
                      child: Icon(
                        item.$2,
                        size: 22,
                        color: context.appColor(AppColorSet.iconOnPrimary),
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      item.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textPrimary),
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 我的成就展示带：展示真实最高分与排名，点击进作品页。
class ProfileHonorBanner extends StatelessWidget {
  const ProfileHonorBanner({
    super.key,
    required this.bestScore,
    required this.rank,
    required this.onTap,
  });

  final int bestScore;
  final int rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          height: 76,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                context.appColor(AppColorSet.brandWash),
                context.appColor(AppColorSet.fillPrimarySubtle),
              ],
            ),
            borderRadius: BorderRadius.circular(
              context.appShape(AppShapeSet.radiusLg),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                SizedBox(
                  width: 96,
                  height: 48,
                  child: Stack(
                    children: [
                      for (var i = 0; i < 3; i++)
                        Positioned(
                          left: i * 22,
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.appColor(AppColorSet.surface),
                            ),
                            padding: const EdgeInsets.all(3),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: _medalColors(context, i),
                                ),
                              ),
                              child: Icon(
                                _medalIcons[i],
                                size: 20,
                                color: context.appColor(
                                  AppColorSet.textOnPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.profileAchievementTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.label)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.textPrimary),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        '${l10n.profileBestScore(bestScore)} · ${l10n.profileRank(rank)}',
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
                    ],
                  ),
                ),
                Icon(
                  AppIcons.chevronRight,
                  size: 20,
                  color: context.appColor(AppColorSet.textTertiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _medalIcons = [AppIcons.trophy, AppIcons.vip, AppIcons.gift];

  List<Color> _medalColors(BuildContext context, int index) {
    return switch (index) {
      0 => [
        context.appColor(AppColorSet.warningSoft),
        context.appColor(AppColorSet.warning),
      ],
      1 => [
        context.appColor(AppColorSet.brandAccent),
        context.appColor(AppColorSet.fillPrimary),
      ],
      _ => [
        context.appColor(AppColorSet.warning),
        context.appColor(AppColorSet.accentPink),
      ],
    };
  }
}

BoxDecoration _surfaceDecoration(BuildContext context) {
  return BoxDecoration(
    color: context.appColor(AppColorSet.surface),
    borderRadius: BorderRadius.circular(context.appShape(AppShapeSet.radiusLg)),
    boxShadow: [
      BoxShadow(
        color: context.appColor(AppColorSet.shadow),
        blurRadius: AppSpacing.md,
        offset: const Offset(0, AppSpacing.xs),
      ),
    ],
  );
}
