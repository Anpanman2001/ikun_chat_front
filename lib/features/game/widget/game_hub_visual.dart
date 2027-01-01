import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../../../utils/app_assets.dart';

enum _HubFilter { all, duel, casual }

/// 游戏中心 P7 暗夜霓虹视觉 Hub：原画 Hero + 真实玩法大卡 + 排行榜冲榜横幅。
class GameHubVisual extends StatefulWidget {
  const GameHubVisual({
    super.key,
    required this.fastest,
    required this.onStartWhack,
    required this.onStartMath,
    required this.onShowLeaderboard,
  });

  final String fastest;
  final VoidCallback onStartWhack;
  final VoidCallback onStartMath;
  final VoidCallback onShowLeaderboard;

  @override
  State<GameHubVisual> createState() => _GameHubVisualState();
}

class _GameHubVisualState extends State<GameHubVisual> {
  _HubFilter _filter = _HubFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final showMath = _filter != _HubFilter.casual;
    final showWhack = _filter != _HubFilter.duel;

    return ColoredBox(
      color: context.appColor(AppColorSet.gameBackdrop),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottomInset + AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHero(context, l10n, topInset),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.gameHeroTag,
                          style: context
                              .appTypography(AppFontSet.titleSmall)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.textOnPrimary,
                                ),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onShowLeaderboard,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: context.appColor(
                            AppColorSet.brandAccent,
                          ),
                        ),
                        child: Text(
                          l10n.gameLeaderboardEntry,
                          style: context
                              .appTypography(AppFontSet.caption)
                              .textStyle
                              .copyWith(
                                color: context.appColor(
                                  AppColorSet.brandAccent,
                                ),
                              ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.sm),
                  _buildFilterChips(context, l10n),
                  SizedBox(height: AppSpacing.md),
                  if (showMath || showWhack)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showMath)
                          Expanded(
                            child: _GameCoverCard(
                              asset: AppAssets.gameNebula,
                              tag: l10n.gameModeMathBadge,
                              tagColor: context.appColor(
                                AppColorSet.fillPrimary,
                              ),
                              title: l10n.gameModeMathTitle,
                              onTap: widget.onStartMath,
                            ),
                          ),
                        if (showMath && showWhack)
                          const SizedBox(width: AppSpacing.md),
                        if (showWhack)
                          Expanded(
                            child: _GameCoverCard(
                              asset: AppAssets.gameArcade,
                              tag: l10n.gameFilterCasual,
                              tagColor: context.appColor(AppColorSet.warning),
                              title: l10n.gameModeWhackTitle,
                              onTap: widget.onStartWhack,
                            ),
                          ),
                      ],
                    ),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    l10n.gamePopularModesTitle,
                    style: context
                        .appTypography(AppFontSet.titleSmall)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.textOnPrimary),
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniModeCard(
                          asset: AppAssets.gameBalls,
                          title: l10n.gameTitle,
                          subtitle: l10n.gameModeWhackDesc,
                          subtitleColor: context.appColor(AppColorSet.gold),
                          onTap: widget.onStartWhack,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _MiniModeCard(
                          asset: AppAssets.gameNebula,
                          title: l10n.gameModeAiRace,
                          subtitle: l10n.gameStartDuel,
                          subtitleColor: context.appColor(
                            AppColorSet.brandAccent,
                          ),
                          onTap: widget.onStartMath,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.lg),
                  _buildRankBanner(context, l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(
    BuildContext context,
    AppLocalizations l10n,
    double topInset,
  ) {
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    final backdrop = context.appColor(AppColorSet.gameBackdrop);

    return SizedBox(
      height: 318,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 266,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(AppAssets.gameHero, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, 0.32, 1],
                      colors: [
                        backdrop.withValues(alpha: 0.6),
                        backdrop.withValues(alpha: 0.08),
                        backdrop,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: topInset + AppSpacing.sm,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs / 2,
                  ),
                  decoration: BoxDecoration(
                    color: context
                        .appColor(AppColorSet.gameCardSurface)
                        .withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(
                      context.appShape(AppShapeSet.radiusPill),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        AppIcons.game,
                        size: 12,
                        color: context.appColor(AppColorSet.brandAccent),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        l10n.gameCenterTitle,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.brandAccent),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _GlassCircleButton(
                  icon: AppIcons.trophy,
                  onTap: widget.onShowLeaderboard,
                ),
              ],
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: 70,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.gameCenterTitle,
                        style: context
                            .appTypography(AppFontSet.titleLarge)
                            .textStyle
                            .copyWith(
                              color: onPrimary,
                              fontSize: 24,
                              height: 30 / 24,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.gameCenterSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(color: onPrimary.withValues(alpha: 0.84)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                _HeroPlayButton(
                  onTap: widget.onStartWhack,
                  label: l10n.gameStartWhack,
                ),
              ],
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: 10,
            child: _BenefitBar(
              onStartMath: widget.onStartMath,
              onShowLeaderboard: widget.onShowLeaderboard,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, AppLocalizations l10n) {
    final items = [
      (_HubFilter.all, l10n.gameFilterAll),
      (_HubFilter.duel, l10n.gameFilterDuel),
      (_HubFilter.casual, l10n.gameFilterCasual),
    ];
    return Row(
      children: [
        for (final item in items) ...[
          InkWell(
            onTap: () => setState(() => _filter = item.$1),
            borderRadius: BorderRadius.circular(
              context.appShape(AppShapeSet.radiusPill),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: _filter == item.$1
                    ? context.appColor(AppColorSet.fillPrimary)
                    : context.appColor(AppColorSet.gameCardSurface),
                borderRadius: BorderRadius.circular(
                  context.appShape(AppShapeSet.radiusPill),
                ),
              ),
              child: Text(
                item.$2,
                style: context
                    .appTypography(AppFontSet.labelSmall)
                    .textStyle
                    .copyWith(
                      color: _filter == item.$1
                          ? context.appColor(AppColorSet.textOnPrimary)
                          : context.appColor(AppColorSet.brandAccent),
                      fontWeight: _filter == item.$1
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ],
    );
  }

  Widget _buildRankBanner(BuildContext context, AppLocalizations l10n) {
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onShowLeaderboard,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                context.appColor(AppColorSet.fillPrimary),
                context.appColor(AppColorSet.fillPrimaryStrong),
              ],
            ),
          ),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                AppIcons.vip,
                size: 24,
                color: context.appColor(AppColorSet.gold),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.gameLeaderboardEntry,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.label)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textOnPrimary),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    Text(
                      l10n.gameLeaderboardEntrySub(widget.fastest),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: context
                                .appColor(AppColorSet.textOnPrimary)
                                .withValues(alpha: 0.82),
                            fontSize: 11,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                height: 28,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.appColor(AppColorSet.textOnPrimary),
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusPill),
                  ),
                ),
                child: Text(
                  l10n.gameRankShortAction,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.fillPrimaryStrong),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitBar extends StatelessWidget {
  const _BenefitBar({
    required this.onStartMath,
    required this.onShowLeaderboard,
  });

  final VoidCallback onStartMath;
  final VoidCallback onShowLeaderboard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.gameCardSurface),
        borderRadius: BorderRadius.circular(
          context.appShape(AppShapeSet.radiusMd),
        ),
        border: Border.all(
          color: context
              .appColor(AppColorSet.brandAccent)
              .withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onStartMath,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Row(
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 16,
                      color: context.appColor(AppColorSet.brandAccent),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        l10n.gameModeAiRace,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(color: onPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Material(
            color: context.appColor(AppColorSet.transparent),
            borderRadius: BorderRadius.circular(
              context.appShape(AppShapeSet.radiusPill),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onShowLeaderboard,
              child: Container(
                height: 28,
                margin: const EdgeInsets.only(right: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      context.appColor(AppColorSet.fillPrimary),
                      context.appColor(AppColorSet.fillPrimaryStrong),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(
                    context.appShape(AppShapeSet.radiusPill),
                  ),
                ),
                child: Text(
                  l10n.gameRankShortAction,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: onPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context
          .appColor(AppColorSet.gameCardSurface)
          .withValues(alpha: 0.82),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(
            icon,
            size: 17,
            color: context.appColor(AppColorSet.textOnPrimary),
          ),
        ),
      ),
    );
  }
}

class _HeroPlayButton extends StatelessWidget {
  const _HeroPlayButton({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: context.appColor(AppColorSet.transparent),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Ink(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.appColor(AppColorSet.brandAccent),
                  context.appColor(AppColorSet.fillPrimary),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: context
                      .appColor(AppColorSet.fillPrimary)
                      .withValues(alpha: 0.5),
                  blurRadius: AppSpacing.xl,
                  offset: const Offset(0, AppSpacing.xs),
                ),
              ],
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              size: 28,
              color: context.appColor(AppColorSet.textOnPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameCoverCard extends StatelessWidget {
  const _GameCoverCard({
    required this.asset,
    required this.tag,
    required this.tagColor,
    required this.title,
    required this.onTap,
  });

  final String asset;
  final String tag;
  final Color tagColor;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 1.52,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(asset, fit: BoxFit.cover),
              const AppImageScrim(topAlpha: 0.08, bottomAlpha: 0.88, radius: 0),
              Positioned(
                top: AppSpacing.sm,
                left: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: BorderRadius.circular(
                      context.appShape(AppShapeSet.radiusSm),
                    ),
                  ),
                  child: Text(
                    tag,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: onPrimary,
                          fontSize: 10,
                          height: 14 / 10,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              Positioned(
                left: AppSpacing.sm + 2,
                right: AppSpacing.sm + 2,
                bottom: AppSpacing.md,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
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
                    ),
                    Icon(AppIcons.chevronRight, size: 16, color: onPrimary),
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

class _MiniModeCard extends StatelessWidget {
  const _MiniModeCard({
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.subtitleColor,
    required this.onTap,
  });

  final String asset;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appColor(AppColorSet.gameCardSurface),
      borderRadius: BorderRadius.circular(
        context.appShape(AppShapeSet.radiusMd),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  context.appShape(AppShapeSet.radiusSm),
                ),
                child: Image.asset(
                  asset,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.labelSmall)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textOnPrimary),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(color: subtitleColor, fontSize: 10),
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
