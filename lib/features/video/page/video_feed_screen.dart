import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_icons.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../../../uikit/widgets/app_search_bar.dart';
import '../controller/video_feed_controller.dart';
import '../model/video_feed_state.dart';
import '../model/video_item.dart';
import '../page/video_player_screen.dart';
import '../widget/video_card.dart';
import '../widget/video_hero_card.dart';

/// 视频 Tab 入口。
class VideoFeedScreen extends StatelessWidget {
  const VideoFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => VideoFeedController(),
      child: const VideoFeedView(),
    );
  }
}

class VideoFeedView extends StatefulWidget {
  const VideoFeedView({super.key});

  @override
  State<VideoFeedView> createState() => _VideoFeedViewState();
}

class _VideoFeedViewState extends State<VideoFeedView> {
  static const categories = ['recommend', 'hot', 'game', 'life'];

  final TextEditingController _searchController = TextEditingController();
  bool _searchExpanded = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    final controller = context.read<VideoFeedController>();
    final next = !_searchExpanded;
    setState(() => _searchExpanded = next);
    if (!next) {
      _searchController.clear();
      controller.setSearch('');
    }
  }

  void _openVideo(VideoItem video, List<VideoItem> related) {
    Navigator.of(context).pushNamed(
      AppRoutes.videoPlayer,
      arguments: VideoPlayerRouteArgs(video: video, related: related),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<VideoFeedController>();
    final state = controller.state;
    final videos = controller.visibleVideos;
    final searching = state.query.trim().isNotEmpty || _searchExpanded;

    return FScaffold(
      childPad: false,
      child: ColoredBox(
        color: context.appColor(AppColorSet.background),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _categoryBar(context, l10n, controller, state),
              if (_searchExpanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: AppSearchBar(
                    compact: true,
                    hintText: l10n.videoSearchHint,
                    controller: _searchController,
                    onChanged: controller.setSearch,
                  ),
                ),
              Expanded(
                child: _body(context, controller, state, videos, searching),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryBar(
    BuildContext context,
    AppLocalizations l10n,
    VideoFeedController controller,
    VideoFeedState state,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 12, AppSpacing.lg, 10),
      child: Row(
        children: [
          for (var i = 0; i < categories.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.xl),
            _CategoryTab(
              label: l10n.videoCategoryLabel(categories[i]),
              selected: state.category == categories[i],
              onTap: () => controller.setCategory(categories[i]),
            ),
          ],
          const Spacer(),
          Material(
            color: context.appColor(AppColorSet.transparent),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _toggleSearch,
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  _searchExpanded ? Icons.close : AppIcons.search,
                  size: 20,
                  color: context.appColor(
                    _searchExpanded
                        ? AppColorSet.fillPrimary
                        : AppColorSet.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    VideoFeedController controller,
    VideoFeedState state,
    List<VideoItem> videos,
    bool searching,
  ) {
    final l10n = AppLocalizations.of(context);
    if (state.loading && videos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null && videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.errorMessage!),
            SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.videoRetry,
              variant: AppButtonVariant.secondary,
              onPressed: controller.loadFeed,
            ),
          ],
        ),
      );
    }

    final heroVideo = !searching && videos.isNotEmpty ? videos.first : null;
    final rest = heroVideo == null ? videos : videos.sublist(1);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return RefreshIndicator(
      onRefresh: controller.loadFeed,
      child: videos.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: AppSpacing.xxl * 3),
                Center(
                  child: Text(
                    l10n.commonNoData,
                    style: context
                        .appTypography(AppFontSet.body)
                        .textStyle
                        .copyWith(
                          color: context.appColor(AppColorSet.textTertiary),
                        ),
                  ),
                ),
              ],
            )
          : CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (heroVideo != null) ...[
                  SliverToBoxAdapter(
                    child: VideoHeroCard(
                      video: heroVideo,
                      onTap: () => _openVideo(heroVideo, videos),
                    ),
                  ),
                  if (rest.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          8,
                          AppSpacing.lg,
                          6,
                        ),
                        child: SizedBox(
                          height: 22,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l10n.videoGuessYouLike,
                                  style: context
                                      .appTypography(AppFontSet.titleSmall)
                                      .textStyle
                                      .copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        height: 22 / 14,
                                      ),
                                ),
                              ),
                              Container(
                                height: 18,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: context.appColor(
                                    AppColorSet.fillPrimaryTint,
                                  ),
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Text(
                                  l10n.videoWaterfallLabel,
                                  style: context
                                      .appTypography(AppFontSet.caption)
                                      .textStyle
                                      .copyWith(
                                        color: context.appColor(
                                          AppColorSet.fillPrimary,
                                        ),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w600,
                                        height: 1.2,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.view_list_rounded,
                                size: 16,
                                color: context.appColor(
                                  AppColorSet.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: SizedBox(height: bottomInset + AppSpacing.xl),
                    ),
                ],
                if (rest.isNotEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      heroVideo == null ? AppSpacing.sm : 0,
                      AppSpacing.lg,
                      bottomInset + AppSpacing.xl,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, rowIndex) {
                        final left = rest[rowIndex * 2];
                        final rightIndex = rowIndex * 2 + 1;
                        final right = rightIndex < rest.length
                            ? rest[rightIndex]
                            : null;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: VideoCard(
                                  video: left,
                                  tagLabel: rowIndex >= 1
                                      ? l10n.videoCategoryLabel(left.category)
                                      : null,
                                  onTap: () => _openVideo(left, videos),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: right == null
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: const EdgeInsets.only(
                                          top: AppSpacing.lg,
                                        ),
                                        child: VideoCard(
                                          video: right,
                                          tagLabel: rowIndex >= 1
                                              ? l10n.videoCategoryLabel(
                                                  right.category,
                                                )
                                              : null,
                                          onTap: () =>
                                              _openVideo(right, videos),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        );
                      }, childCount: (rest.length / 2).ceil()),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _CategoryTab extends StatelessWidget {
  const _CategoryTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 26,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                label,
                style: context
                    .appTypography(AppFontSet.label)
                    .textStyle
                    .copyWith(
                      fontSize: selected ? 16 : 13,
                      color: context.appColor(
                        selected
                            ? AppColorSet.textPrimary
                            : AppColorSet.textMuted,
                      ),
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                      height: 1.2,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: selected ? 26 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: context.appColor(AppColorSet.fillPrimary),
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
        ],
      ),
    );
  }
}
