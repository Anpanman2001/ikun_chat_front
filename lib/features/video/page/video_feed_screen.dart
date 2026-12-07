import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../l10n/app_localizations.dart';
import '../../../uikit/theme/app_color_set.dart';
import '../../../uikit/theme/app_font_set.dart';
import '../../../uikit/theme/app_shape_set.dart';
import '../../../uikit/theme/app_spacing.dart';
import '../../../uikit/theme/app_theme_scope.dart';
import '../../../uikit/widgets/app_button.dart';
import '../controller/video_feed_controller.dart';
import '../model/video_feed_state.dart';
import '../page/video_player_screen.dart';
import '../widget/video_card.dart';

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

class VideoFeedView extends StatelessWidget {
  const VideoFeedView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = context.watch<VideoFeedController>();
    final state = controller.state;

    final categories = [
      ('recommend', l10n.videoCategoryRecommend),
      ('hot', l10n.videoCategoryHot),
      ('game', l10n.videoCategoryGame),
      ('life', l10n.videoCategoryLife),
    ];

    return FScaffold(
      childPad: false,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: TextField(
                onChanged: controller.setSearch,
                decoration: InputDecoration(
                  hintText: l10n.videoSearchHint,
                  hintStyle: context
                      .appTypography(AppFontSet.body)
                      .textStyle
                      .copyWith(
                        color: context.appColor(AppColorSet.textTertiary),
                      ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: context.appColor(AppColorSet.textSecondary),
                  ),
                  filled: true,
                  fillColor: context.appColor(AppColorSet.surface),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      context.appShape(AppShapeSet.radiusPill),
                    ),
                    borderSide: BorderSide(
                      color: context.appColor(AppColorSet.border),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      context.appShape(AppShapeSet.radiusPill),
                    ),
                    borderSide: BorderSide(
                      color: context.appColor(AppColorSet.border),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: AppSpacing.xl * 2,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: categories.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (_, index) {
                  final (key, label) = categories[index];
                  final selected = key == state.category;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => controller.setCategory(key),
                    backgroundColor: context.appColor(AppColorSet.surface),
                    selectedColor: context.appColor(
                      AppColorSet.fillPrimarySubtle,
                    ),
                    labelStyle: context
                        .appTypography(AppFontSet.bodySmall)
                        .textStyle
                        .copyWith(
                          color: selected
                              ? context.appColor(AppColorSet.fillPrimary)
                              : context.appColor(AppColorSet.textSecondary),
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                    side: BorderSide(
                      color: context.appColor(AppColorSet.border),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        context.appShape(AppShapeSet.radiusPill),
                      ),
                    ),
                    showCheckmark: false,
                  );
                },
              ),
            ),
            SizedBox(height: AppSpacing.sm),
            Expanded(child: _body(context, controller, state, l10n)),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    VideoFeedController controller,
    VideoFeedState state,
    AppLocalizations l10n,
  ) {
    final videos = controller.visibleVideos;
    if (state.loading && videos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.errorMessage != null) {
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

    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.sm),
      itemCount: videos.length,
      physics: const AlwaysScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.sm,
        crossAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.78,
      ),
      itemBuilder: (_, index) {
        final video = videos[index];
        return VideoCard(
          video: video,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.videoPlayer,
            arguments: VideoPlayerRouteArgs(video: video),
          ),
        );
      },
    );
  }
}
