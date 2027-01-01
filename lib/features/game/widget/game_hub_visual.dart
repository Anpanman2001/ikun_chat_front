import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/state/auth_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_network_image.dart';
import '../../../utils/app_assets.dart';

enum _HubFilter { all, duel, casual, role }

/// 游戏中心 P7-2 暗夜霓虹 Hub：严格对齐设计稿坐标与模块顺序，动作全部绑定真实功能。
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
  final TextEditingController _searchController = TextEditingController();
  _HubFilter _filter = _HubFilter.all;
  bool _searchOpen = false;
  bool _showMore = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openWelfare() {
    final userName = AuthController.instance.nickname ?? '';
    if (userName.isEmpty) {
      widget.onShowLeaderboard();
      return;
    }
    Navigator.of(context).pushNamed(
      AppRoutes.welfare,
      arguments: WelfareRouteArgs(userName: userName),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: context.appColor(AppColorSet.gameBackdrop),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: bottomInset + AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTopBlock(context, l10n, topInset),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.md),
                  _headerRow(
                    context,
                    title: l10n.gameHotGamesTitle,
                    action: l10n.gameRankShortLink,
                    titleSize: 16,
                    height: 24,
                    onTap: widget.onShowLeaderboard,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _GameCoverCard(
                          asset: AppAssets.gameArcade,
                          tag: l10n.gameTagHot,
                          tagColor: context
                              .appColor(AppColorSet.fillPrimary)
                              .withValues(alpha: 0.95),
                          title: l10n.gameModeMathTitle,
                          onTap: widget.onStartMath,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _GameCoverCard(
                          asset: AppAssets.gameNebula,
                          tag: l10n.gameTagNew,
                          tagColor: context
                              .appColor(AppColorSet.warning)
                              .withValues(alpha: 0.95),
                          title: l10n.gameModeWhackTitle,
                          onTap: widget.onStartWhack,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  _buildFilterChips(context, l10n),
                  const SizedBox(height: AppSpacing.md),
                  _headerRow(
                    context,
                    title: l10n.gamePopularModesTitle,
                    action: l10n.gameMoreAction,
                    titleSize: 15,
                    height: 22,
                    onTap: () => setState(() => _showMore = !_showMore),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ..._buildMiniSections(context, l10n),
                  const SizedBox(height: AppSpacing.md),
                  _buildRankBanner(context, l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerRow(
    BuildContext context, {
    required String title,
    required String action,
    required double titleSize,
    required double height,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context
                  .appTypography(AppFontSet.titleSmall)
                  .textStyle
                  .copyWith(
                    color: context.appColor(AppColorSet.textOnPrimary),
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  action,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.brandAccent),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 13,
                  color: context.appColor(AppColorSet.brandAccent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBlock(
    BuildContext context,
    AppLocalizations l10n,
    double topInset,
  ) {
    final backdrop = context.appColor(AppColorSet.gameBackdrop);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);

    return SizedBox(
      height: 310,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 260,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(AppAssets.gameHero, fit: BoxFit.cover),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0, 0.35, 1],
                      colors: [
                        backdrop.withValues(alpha: 0.55),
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
            top: topInset + 14,
            left: AppSpacing.lg,
            child: Container(
              height: 22,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              decoration: BoxDecoration(
                color: context
                    .appColor(AppColorSet.gameCardSurface)
                    .withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(11),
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
                    l10n.gameSeasonStatusTag,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.fillPrimaryTint),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: topInset + 9,
            right: AppSpacing.lg,
            child: Row(
              children: [
                _GlassCircleButton(
                  icon: Icons.notifications_none_rounded,
                  onTap: widget.onShowLeaderboard,
                ),
                const SizedBox(width: AppSpacing.sm),
                _GlassCircleButton(
                  icon: Icons.search_rounded,
                  onTap: () => setState(() {
                    _searchOpen = !_searchOpen;
                    if (!_searchOpen) {
                      _searchController.clear();
                    }
                  }),
                ),
              ],
            ),
          ),
          if (_searchOpen)
            Positioned(
              top: topInset + 46,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              child: Container(
                height: 36,
                decoration: BoxDecoration(
                  color: context
                      .appColor(AppColorSet.gameCardSurface)
                      .withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  style: context
                      .appTypography(AppFontSet.bodySmall)
                      .textStyle
                      .copyWith(color: onPrimary),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    hintText: l10n.gameSearchHint,
                    hintStyle: context
                        .appTypography(AppFontSet.bodySmall)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.gameTabInactive),
                        ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: AppSpacing.lg,
            right: 82,
            top: 179,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 14,
                      color: context.appColor(AppColorSet.gold),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.gameWeeklyTopTag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context
                            .appTypography(AppFontSet.caption)
                            .textStyle
                            .copyWith(
                              color: context.appColor(AppColorSet.gold),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              height: 18 / 11,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.gameHeroShowcaseTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.titleLarge)
                      .textStyle
                      .copyWith(
                        color: onPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        height: 32 / 23,
                      ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.gameHeroShowcaseSub,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: onPrimary.withValues(alpha: 0.85),
                        fontSize: 11,
                        height: 16 / 11,
                      ),
                ),
              ],
            ),
          ),
          Positioned(
            right: AppSpacing.lg,
            top: 200,
            child: _HeroPlayButton(
              onTap: widget.onStartMath,
              label: l10n.gameStartDuel,
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: 262,
            child: _BenefitBar(
              onStartMath: widget.onStartMath,
              onOpenWelfare: _openWelfare,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, AppLocalizations l10n) {
    final items = [
      (_HubFilter.all, l10n.gameFilterAll, 52),
      (_HubFilter.duel, l10n.gameFilterDuel, 78),
      (_HubFilter.casual, l10n.gameFilterCasual, 78),
      (_HubFilter.role, l10n.gameFilterRole, 96),
    ];
    return SizedBox(
      height: 26,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              flex: items[i].$3,
              child: Material(
                color: _filter == items[i].$1
                    ? context.appColor(AppColorSet.fillPrimary)
                    : context.appColor(AppColorSet.gameCardSurface),
                borderRadius: BorderRadius.circular(13),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() => _filter = items[i].$1),
                  child: Center(
                    child: Text(
                      items[i].$2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: _filter == items[i].$1
                                ? context.appColor(AppColorSet.textOnPrimary)
                                : context.appColor(AppColorSet.brandAccent),
                            fontSize: 10.5,
                            fontWeight: _filter == items[i].$1
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _buildMiniSections(BuildContext context, AppLocalizations l10n) {
    final query = _searchController.text.trim().toLowerCase();
    bool matches(String title) =>
        query.isEmpty || title.toLowerCase().contains(query);

    final all = [
      _MiniGameItem(
        asset: AppAssets.gameBalls,
        title: l10n.gameMiniWhackTitle,
        subtitle: l10n.gameMiniWhackSub,
        subtitleColor: context.appColor(AppColorSet.gold),
        filter: _HubFilter.casual,
        onTap: widget.onStartWhack,
      ),
      _MiniGameItem(
        asset: AppAssets.gameCard3,
        title: l10n.gameMiniMathTitle,
        subtitle: l10n.gameMiniMathSub,
        subtitleColor: context.appColor(AppColorSet.brandAccent),
        filter: _HubFilter.duel,
        onTap: widget.onStartMath,
      ),
      _MiniGameItem(
        asset: AppAssets.gameNebula,
        title: l10n.gameMiniRoleTitle,
        subtitle: l10n.gameMiniRoleSub,
        subtitleColor: context.appColor(AppColorSet.brandAccent),
        filter: _HubFilter.role,
        onTap: widget.onStartMath,
      ),
    ];

    final filtered = all.where((item) {
      final filterOk = _filter == _HubFilter.all || item.filter == _filter;
      return filterOk && matches(item.title);
    }).toList();

    if (filtered.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Text(
            l10n.chatSearchNoResults,
            textAlign: TextAlign.center,
            style: context
                .appTypography(AppFontSet.bodySmall)
                .textStyle
                .copyWith(color: context.appColor(AppColorSet.gameTabInactive)),
          ),
        ),
      ];
    }

    Widget rowOf(List<_MiniGameItem> items) {
      return Row(
        children: [
          Expanded(
            child: _MiniModeCard(
              asset: items[0].asset,
              title: items[0].title,
              subtitle: items[0].subtitle,
              subtitleColor: items[0].subtitleColor,
              onTap: items[0].onTap,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: items.length > 1
                ? _MiniModeCard(
                    asset: items[1].asset,
                    title: items[1].title,
                    subtitle: items[1].subtitle,
                    subtitleColor: items[1].subtitleColor,
                    onTap: items[1].onTap,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      );
    }

    final firstPair = filtered.take(2).toList();
    final rest = _showMore
        ? filtered.skip(2).toList()
        : const <_MiniGameItem>[];
    return [
      rowOf(firstPair),
      if (rest.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        rowOf(rest),
      ],
    ];
  }

  Widget _buildRankBanner(BuildContext context, AppLocalizations l10n) {
    return Material(
      color: context.appColor(AppColorSet.transparent),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onShowLeaderboard,
        child: Ink(
          height: 52,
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
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.md),
              Icon(
                AppIcons.vip,
                size: 22,
                color: context.appColor(AppColorSet.gold),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.gameSeasonRankTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context
                          .appTypography(AppFontSet.label)
                          .textStyle
                          .copyWith(
                            color: context.appColor(AppColorSet.textOnPrimary),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            height: 20 / 12.5,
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
                            color: context.appColor(
                              AppColorSet.fillPrimaryTint,
                            ),
                            fontSize: 9.5,
                            height: 14 / 9.5,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: Container(
                  width: 60,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.appColor(AppColorSet.textOnPrimary),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(
                    l10n.gameRankShortAction,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: context.appColor(
                            AppColorSet.fillPrimaryStrong,
                          ),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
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

class _MiniGameItem {
  const _MiniGameItem({
    required this.asset,
    required this.title,
    required this.subtitle,
    required this.subtitleColor,
    required this.filter,
    required this.onTap,
  });

  final String asset;
  final String title;
  final String subtitle;
  final Color subtitleColor;
  final _HubFilter filter;
  final VoidCallback onTap;
}

class _BenefitBar extends StatelessWidget {
  const _BenefitBar({required this.onStartMath, required this.onOpenWelfare});

  final VoidCallback onStartMath;
  final VoidCallback onOpenWelfare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onPrimary = context.appColor(AppColorSet.textOnPrimary);
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: context.appColor(AppColorSet.gameCardSurface),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: context
              .appColor(AppColorSet.brandAccent)
              .withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.md),
          InkWell(
            onTap: onOpenWelfare,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.card_giftcard_rounded,
                  size: 16,
                  color: context.appColor(AppColorSet.gold),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.gameBenefitDailyText,
                  maxLines: 1,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: onPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 1,
                height: 28,
                color: onPrimary.withValues(alpha: 0.12),
              ),
            ),
          ),
          InkWell(
            onTap: onStartMath,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bolt_rounded,
                  size: 16,
                  color: context.appColor(AppColorSet.brandAccent),
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.gameBoostStatusText,
                  maxLines: 1,
                  style: context
                      .appTypography(AppFontSet.caption)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.brandAccent),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Material(
              color: context.appColor(AppColorSet.transparent),
              borderRadius: BorderRadius.circular(13),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOpenWelfare,
                child: Ink(
                  width: 68,
                  height: 26,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        context.appColor(AppColorSet.accentPurpleMid),
                        context.appColor(AppColorSet.fillPrimaryStrong),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: Text(
                      l10n.gameClaimBenefitAction,
                      style: context
                          .appTypography(AppFontSet.caption)
                          .textStyle
                          .copyWith(
                            color: onPrimary,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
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
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 16,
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
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.appColor(AppColorSet.accentPurpleMid),
                  context.appColor(AppColorSet.fillPrimary),
                ],
              ),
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
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 99,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(asset, fit: BoxFit.cover),
              const AppImageScrim(topAlpha: 0.05, bottomAlpha: 0.95, radius: 0),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  height: 19,
                  padding: const EdgeInsets.symmetric(horizontal: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tagColor,
                    borderRadius: BorderRadius.circular(9.5),
                  ),
                  child: Text(
                    tag,
                    maxLines: 1,
                    style: context
                        .appTypography(AppFontSet.caption)
                        .textStyle
                        .copyWith(
                          color: onPrimary,
                          fontSize: 9,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 9,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context
                      .appTypography(AppFontSet.label)
                      .textStyle
                      .copyWith(
                        color: onPrimary,
                        fontSize: 12.5,
                        height: 20 / 12.5,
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
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    asset,
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 1),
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
                                color: context.appColor(
                                  AppColorSet.textOnPrimary,
                                ),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                height: 20 / 12,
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
                              .copyWith(
                                color: subtitleColor,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w500,
                                height: 16 / 9.5,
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
    );
  }
}
