import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';

/// 我的页三栏数据卡：严格按 P7-4 顺序为「获赞 | 关注 | 粉丝」。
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
      (l10n.profileLikes, likes),
      (l10n.profileFollowers, followers),
      (l10n.profileFans, fans),
    ];
    return Container(
      height: 64,
      decoration: _surfaceDecoration(context, radius: 16),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 32,
                color: context.appColor(AppColorSet.border),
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
                        .copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          height: 24 / 17,
                          color: context.appColor(AppColorSet.textPrimary),
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    items[i].$1,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          fontSize: 10.5,
                          height: 18 / 10.5,
                          color: context.appColor(AppColorSet.textMuted),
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

/// 签到福利渐变视觉大卡：左文右钮 + 右上角外浮 `+10` 圆标（不压按钮）。
class ProfileCheckInCard extends StatelessWidget {
  const ProfileCheckInCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = context.appColor(AppColorSet.fillPrimary);
    return SizedBox(
      height: 98,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: context.appColor(AppColorSet.transparent),
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Ink(
                height: 98,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      primary,
                      context.appColor(AppColorSet.fillPrimaryStrong),
                    ],
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned(
                      right: 52,
                      top: 20,
                      child: _GlowCircle(size: 56, alpha: 0.18),
                    ),
                    Positioned(
                      right: 132,
                      bottom: 6,
                      child: _GlowCircle(size: 32, alpha: 0.16),
                    ),
                    Positioned(
                      left: 12,
                      top: 12,
                      child: Container(
                        height: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: context
                              .appColor(AppColorSet.textOnPrimary)
                              .withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          l10n.profileDailyBenefitTag,
                          style: context
                              .appTypography(AppFontSet.caption)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.textOnPrimary,
                                ),
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 96,
                      top: 38,
                      child: Text(
                        l10n.profileCheckInTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.titleSmall)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.textOnPrimary,
                              ),
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              height: 22 / 15.5,
                            ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      right: 96,
                      top: 64,
                      child: Text(
                        l10n.profileCheckInSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(
                                AppColorSet.fillPrimaryTint,
                              ),
                              fontSize: 10,
                              height: 16 / 10,
                            ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      top: 34,
                      child: Container(
                        width: 76,
                        height: 32,
                        decoration: BoxDecoration(
                          color: context.appColor(AppColorSet.textOnPrimary),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.profileCheckInAction,
                              style: context
                                  .appTypography(AppFontSet.caption)
                                  .textStyle
                                  .copyWith(
                                    color: context.appColor(
                                      AppColorSet.fillPrimaryStrong,
                                    ),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 13,
                              color: context.appColor(
                                AppColorSet.fillPrimaryStrong,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Positioned(right: 14, top: -2, child: _CoinBadge()),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context
            .appColor(AppColorSet.brandAccent)
            .withValues(alpha: alpha),
      ),
    );
  }
}

class _CoinBadge extends StatelessWidget {
  const _CoinBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            context.appColor(AppColorSet.warningPale),
            context.appColor(AppColorSet.warning),
          ],
        ),
      ),
      child: Text(
        '+10',
        style: context
            .appTypography(AppFontSet.caption)
            .textStyle
            .copyWith(
              color: context.appColor(AppColorSet.textOnWarning),
              fontSize: 10,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
      ),
    );
  }
}

/// 四色渐变图标宫格：严格对齐 P7-4（我的钱包 / 勋章墙 / 创作中心 / 游戏战绩）。
class ProfileColorGridCard extends StatelessWidget {
  const ProfileColorGridCard({
    super.key,
    required this.onWallet,
    required this.onMedals,
    required this.onCreator,
    required this.onGameStats,
  });

  final VoidCallback onWallet;
  final VoidCallback onMedals;
  final VoidCallback onCreator;
  final VoidCallback onGameStats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      (
        l10n.profileWalletLabel,
        Icons.card_giftcard_rounded,
        [
          context.appColor(AppColorSet.accentPurpleMid),
          context.appColor(AppColorSet.fillPrimary),
        ],
        onWallet,
      ),
      (
        l10n.profileMedalWallLabel,
        Icons.emoji_events_rounded,
        [
          context.appColor(AppColorSet.accentAmber),
          context.appColor(AppColorSet.accentOrange),
        ],
        onMedals,
      ),
      (
        l10n.profileCreatorLabel,
        Icons.videocam_outlined,
        [
          context.appColor(AppColorSet.accentPinkSoft),
          context.appColor(AppColorSet.accentPink),
        ],
        onCreator,
      ),
      (
        l10n.profileGameStatsLabel,
        Icons.sports_esports_rounded,
        [
          context.appColor(AppColorSet.accentTealSoft),
          context.appColor(AppColorSet.accentTeal),
        ],
        onGameStats,
      ),
    ];
    return Container(
      height: 98,
      decoration: _surfaceDecoration(context, radius: 18),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: InkWell(
                onTap: item.$4,
                borderRadius: BorderRadius.circular(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: item.$3,
                        ),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        item.$2,
                        size: 22,
                        color: context.appColor(AppColorSet.iconOnPrimary),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textPrimary),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            height: 16 / 10,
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

/// 成就徽章展示带：浅紫渐变底 + 白环三枚叠章 + 标题/副标题 + 右箭头。
class ProfileHonorBanner extends StatelessWidget {
  const ProfileHonorBanner({
    super.key,
    required this.badgeCount,
    required this.onTap,
  });

  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: BorderRadius.circular(AppSpacing.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          height: 80,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                context.appColor(AppColorSet.brandWash),
                context.appColor(AppColorSet.fillPrimaryTint),
              ],
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 108,
                height: 48,
                child: Stack(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Positioned(
                        left: i * 26,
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
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileLitBadges('$badgeCount'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.label)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textPrimary),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            height: 20 / 12.5,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.profileBadgeUnlockSub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textMuted),
                            fontSize: 10,
                            height: 16 / 10,
                          ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: context.appColor(AppColorSet.textTertiary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _medalIcons = [
    Icons.star_rounded,
    AppIcons.vip,
    Icons.local_fire_department_rounded,
  ];

  List<Color> _medalColors(BuildContext context, int index) {
    return switch (index) {
      0 => [
        context.appColor(AppColorSet.gold),
        context.appColor(AppColorSet.warning),
      ],
      1 => [
        context.appColor(AppColorSet.brandAccent),
        context.appColor(AppColorSet.fillPrimary),
      ],
      _ => [
        context.appColor(AppColorSet.accentOrangeSoft),
        context.appColor(AppColorSet.accentOrange),
      ],
    };
  }
}

BoxDecoration _surfaceDecoration(BuildContext context, {double radius = 16}) {
  return BoxDecoration(
    color: context.appColor(AppColorSet.surface),
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: context.appColor(AppColorSet.shadow).withValues(alpha: 0.05),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
